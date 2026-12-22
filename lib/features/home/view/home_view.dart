import 'package:ac_dto/ac_dto.dart';
import 'package:ac_styleguide/ac_styleguide.dart';
import 'package:ac_ui_components/ac_ui_components.dart';
import 'package:aircopy/features/discovery/cubit/discovery_cubit.dart';
import 'package:aircopy/features/discovery/cubit/discovery_state.dart';
import 'package:aircopy/features/files/cubit/files_cubit.dart';
import 'package:aircopy/features/home/view/address_dialog.dart';
import 'package:aircopy/features/home/view/files_section.dart';
import 'package:aircopy/features/shared/view/ac_strings.dart';
import 'package:aircopy/features/transfer/cubit/send_cubit.dart';
import 'package:aircopy/main/app/ac_navigator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

final class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

final class _HomeViewState extends State<HomeView> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => context.read<DiscoveryCubit>().refreshAddress(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.appColors;
    return Scaffold(
      backgroundColor: colors.lightBackground,
      appBar: AppBar(
        backgroundColor: colors.lightBackground,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'airCopy',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            tooltip: context.tr('home.settings'),
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => AppNavigator.navigateWith<void>(
              context,
              to: AppNavRoute.settings,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    children: [
                      const FilesSection(),
                      ACSectionLabel(context.tr('home.devices')),
                      _DevicesSection(onSend: _send),
                    ],
                  ),
                ),
                const _SelfFooter(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Asks for files first if none are chosen yet.
  Future<void> _send(NearbyDevice device) async {
    final files = context.read<FilesCubit>();
    final send = context.read<SendCubit>();
    final self = context.read<DiscoveryCubit>().state.self;
    if (files.state.files.isEmpty) {
      await files.pick();
    }
    if (self != null) {
      send.send(self: self, to: device, files: files.state.files);
    }
  }
}

final class _DevicesSection extends StatelessWidget {
  const _DevicesSection({required this.onSend});

  final ValueChanged<NearbyDevice> onSend;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.appColors;
    return BlocBuilder<DiscoveryCubit, DiscoveryState>(
      builder: (context, state) {
        final problem = switch (state.status) {
          DiscoveryStatus.hidden => 'home.error.discovery',
          DiscoveryStatus.offline => 'home.error.receiving',
          DiscoveryStatus.starting || DiscoveryStatus.online => null,
        };
        return Column(
          children: [
            if (problem != null) ...[
              ACMessageBanner(
                message: context.tr(problem),
                actionTitle: context.tr('home.error.retry'),
                onAction: context.read<DiscoveryCubit>().retry,
              ),
              const SizedBox(height: 12),
            ],
            ACGroupedSurface(
              children: [
                if (state.devices.isEmpty && problem == null)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      context.tr('home.devices.searching'),
                      style: TextStyle(color: colors.gray, fontSize: 13),
                    ),
                  ),
                for (final device in state.devices)
                  ACDeviceTile(
                    key: ValueKey(device.id),
                    name: device.name,
                    icon: platformIcon(device.platform),
                    onTap: () => onSend(device),
                  ),
                ACGroupedRow(
                  title: context.tr('home.devices.address'),
                  leading: Icon(Icons.dialpad, size: 20, color: colors.gray),
                  onTap: () async {
                    final address = await showAddressDialog(context);
                    if (address != null) {
                      onSend(address.toDevice());
                    }
                  },
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

final class _SelfFooter extends StatelessWidget {
  const _SelfFooter();

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.appColors;
    return BlocBuilder<DiscoveryCubit, DiscoveryState>(
      builder: (context, state) {
        final self = state.self;
        if (self == null) {
          return const SizedBox.shrink();
        }
        final address = state.address ?? '';
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
          child: Column(
            children: [
              Text(
                context.tr('home.self', {'name': self.name}),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: colors.gray, fontSize: 12),
              ),
              if (address.isNotEmpty)
                SelectableText(
                  address,
                  style: TextStyle(color: context.theme.ink, fontSize: 13),
                ),
            ],
          ),
        );
      },
    );
  }
}
