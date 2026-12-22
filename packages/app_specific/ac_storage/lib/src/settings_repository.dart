import 'dart:io';
import 'dart:ui';

import 'package:ac_storage/src/interface_theme.dart';
import 'package:ac_storage/src/storage_key.dart';
import 'package:ac_utils/ac_utils.dart';
import 'package:utils/utils.dart';

final class ACAppSettingsRepository {
  ACAppSettingsRepository({
    AppValueStorable? valueStorage,
    String Function()? systemLanguageCode,
    String Function()? hostName,
  }) : _valueStorage = valueStorage ?? ValueStorageProvider(),
       _systemLanguageCode = systemLanguageCode ?? _platformLanguageCode,
       _hostName = hostName ?? _platformHostName;

  final AppValueStorable _valueStorage;
  final String Function() _systemLanguageCode;
  final String Function() _hostName;

  static String _platformLanguageCode() =>
      PlatformDispatcher.instance.locale.languageCode;

  static String _platformHostName() => Platform.localHostname;
}

extension AppSettings on ACAppSettingsRepository {
  Future<String> appVersion() => AppVersionFetcher.fetchAppVersion();

  Future<InterfaceTheme> get interfaceTheme async {
    final rawValue = await _valueStorage.retriveValue<int>(
      AppValueStorageKey.interfaceThemeType.name,
    );
    return InterfaceTheme.fromRawValue(
      rawValue ?? InterfaceTheme.system.rawValue,
    );
  }

  Future<bool> updateInterfaceThemeSelection(InterfaceTheme theme) =>
      _valueStorage.storeValue(
        theme.rawValue,
        AppValueStorageKey.interfaceThemeType.name,
      );

  /// The chosen language, or the system one until the user picks.
  Future<AppLanguageCode> get currentLanguage async {
    final code = await _valueStorage.retriveValue<String>(
      AppValueStorageKey.languageCode.name,
    );
    return AppLanguageCode.fromCode(code ?? _systemLanguageCode());
  }

  Future<bool> updateSelectedLanguage(AppLanguageCode language) => _valueStorage
      .storeValue(language.code(), AppValueStorageKey.languageCode.name);

  /// The chosen device name, or the computer's own.
  Future<String> get deviceName async {
    final name = await _valueStorage.retriveValue<String>(
      AppValueStorageKey.deviceName.name,
    );
    if (name != null && name.isNotEmpty) {
      return name;
    }
    final hostName = _hostName().replaceFirst(
      RegExp(r'\.(local|lan|home)$', caseSensitive: false),
      '',
    );
    return hostName.isEmpty ? 'airCopy' : hostName;
  }

  /// An empty [name] restores the default.
  Future<bool> updateDeviceName(String name) =>
      _valueStorage.storeValue(name, AppValueStorageKey.deviceName.name);

  Future<({String path, String grant})?> loadSaveFolder() async {
    final path = await _valueStorage.retriveValue<String>(
      AppValueStorageKey.saveFolderPath.name,
    );
    final grant = await _valueStorage.retriveValue<String>(
      AppValueStorageKey.saveFolderGrant.name,
    );
    return path == null || grant == null ? null : (path: path, grant: grant);
  }

  Future<void> storeSaveFolder({
    required String path,
    required String grant,
  }) async {
    await _valueStorage.storeValue(
      path,
      AppValueStorageKey.saveFolderPath.name,
    );
    await _valueStorage.storeValue(
      grant,
      AppValueStorageKey.saveFolderGrant.name,
    );
  }

  Future<void> clearSaveFolder() async {
    await _valueStorage.dropValueFor(AppValueStorageKey.saveFolderPath.name);
    await _valueStorage.dropValueFor(AppValueStorageKey.saveFolderGrant.name);
  }
}
