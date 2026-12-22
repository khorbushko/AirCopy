import 'dart:async';
import 'dart:io';
import 'dart:ui' show AppExitResponse;

import 'package:ac_discovery/ac_discovery.dart';
import 'package:ac_storage/ac_storage.dart';
import 'package:ac_styleguide/ac_styleguide.dart';
import 'package:ac_transfer/ac_transfer.dart';
import 'package:aircopy/features/discovery/cubit/discovery_cubit.dart';
import 'package:aircopy/features/files/cubit/files_cubit.dart';
import 'package:aircopy/features/files/service/file_picker_service.dart';
import 'package:aircopy/features/settings/cubit/settings_cubit.dart';
import 'package:aircopy/features/settings/cubit/settings_state.dart';
import 'package:aircopy/features/transfer/cubit/receive_cubit.dart';
import 'package:aircopy/features/transfer/cubit/send_cubit.dart';
import 'package:aircopy/features/transfer/view/transfer_overlay.dart';
import 'package:aircopy/main/app/ac_navigator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_locales/flutter_locales.dart';

final class ACApp extends StatefulWidget {
  const ACApp({
    super.key,
    required this.settingsRepository,
    this.saveFolder,
    this.discoveryService,
    this.transferService,
    this.filePicker = const SystemFilePickerService(),
    this.resolveAddresses = localAddresses,
  });

  final ACAppSettingsRepository settingsRepository;

  /// The rest is replaced in tests only.
  final SaveFolder? saveFolder;
  final DeviceDiscoveryService? discoveryService;
  final FileTransferService? transferService;
  final FilePickerService filePicker;
  final Future<List<String>> Function() resolveAddresses;

  @override
  State<ACApp> createState() => _ACAppState();
}

final class _ACAppState extends State<ACApp> {
  late final SaveFolder _saveFolder;
  late final DeviceDiscoveryService _discoveryService;
  late final FileTransferService _transferService;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _saveFolder =
        widget.saveFolder ??
        SaveFolder(settingsRepository: widget.settingsRepository);
    _discoveryService = widget.discoveryService ?? MdnsDeviceDiscoveryService();
    _transferService =
        widget.transferService ??
        LanFileTransferService(resolveSaveFolder: _saveFolder.path);
    // Withdraws the advertisement, so others do not keep a dead entry.
    _lifecycle = AppLifecycleListener(
      onExitRequested: () async {
        await _discoveryService.stop().timeout(
          const Duration(seconds: 1),
          onTimeout: () {},
        );
        return AppExitResponse.exit;
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    unawaited(_discoveryService.dispose());
    unawaited(_transferService.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => SettingsCubit(
            settingsRepository: widget.settingsRepository,
            saveFolder: _saveFolder,
            filePicker: widget.filePicker,
          )..load(),
        ),
        BlocProvider(
          create: (context) => DiscoveryCubit(
            discoveryService: _discoveryService,
            transferService: _transferService,
            platform: DevicePlatform.fromName(Platform.operatingSystem),
            resolveAddresses: widget.resolveAddresses,
          ),
        ),
        BlocProvider(
          create: (context) => FilesCubit(filePicker: widget.filePicker),
        ),
        BlocProvider(
          create: (context) => SendCubit(transferService: _transferService),
        ),
        BlocProvider(
          lazy: false,
          create: (context) => ReceiveCubit(
            transferService: _transferService,
            saveFolder: _saveFolder,
          ),
        ),
      ],
      child: const ACRootAppView(),
    );
  }
}

final class ACRootAppView extends StatelessWidget {
  const ACRootAppView({super.key});

  @override
  Widget build(BuildContext context) {
    return LocaleBuilder(
      builder: (locale) => BlocConsumer<SettingsCubit, SettingsState>(
        listenWhen: (previous, current) => current.loaded,
        listener: (context, state) => _applySettings(context, state),
        buildWhen: (previous, current) => previous.theme != current.theme,
        builder: (context, state) => MaterialApp(
          title: 'airCopy',
          debugShowCheckedModeBanner: false,
          initialRoute: AppNavRoute.root.path,
          onGenerateRoute: AppNavigator.generateNamedRoutes,
          localizationsDelegates: Locales.delegates,
          supportedLocales: Locales.supportedLocales,
          locale: locale,
          theme: ACAppTheme.light,
          darkTheme: ACAppTheme.dark,
          themeMode: state.theme.mode(),
          builder: (context, child) => TransferOverlay(child: child!),
        ),
      ),
    );
  }

  void _applySettings(BuildContext context, SettingsState state) {
    final code = state.language.code();
    if (Locales.currentLocale(context)?.languageCode != code) {
      Locales.change(context, code);
    }
    final discovery = context.read<DiscoveryCubit>();
    if (discovery.state.self == null) {
      unawaited(discovery.start(deviceName: state.deviceName));
    } else {
      unawaited(discovery.rename(state.deviceName));
    }
  }
}
