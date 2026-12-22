import 'package:ac_storage/ac_storage.dart';
import 'package:ac_utils/ac_utils.dart';
import 'package:equatable/equatable.dart';

final class SettingsState extends Equatable {
  const SettingsState({
    this.loaded = false,
    this.language = AppLanguageCode.en,
    this.theme = InterfaceTheme.system,
    this.deviceName = '',
    this.saveFolder = '',
    this.saveFolderFailures = 0,
    this.appVersion = '',
  });

  final bool loaded;
  final AppLanguageCode language;
  final InterfaceTheme theme;
  final String deviceName;
  final String saveFolder;

  /// Grows whenever a picked folder was refused, so the view can say so each
  /// time.
  final int saveFolderFailures;
  final String appVersion;

  SettingsState copyWith({
    bool? loaded,
    AppLanguageCode? language,
    InterfaceTheme? theme,
    String? deviceName,
    String? saveFolder,
    int? saveFolderFailures,
    String? appVersion,
  }) {
    return SettingsState(
      loaded: loaded ?? this.loaded,
      language: language ?? this.language,
      theme: theme ?? this.theme,
      deviceName: deviceName ?? this.deviceName,
      saveFolder: saveFolder ?? this.saveFolder,
      saveFolderFailures: saveFolderFailures ?? this.saveFolderFailures,
      appVersion: appVersion ?? this.appVersion,
    );
  }

  @override
  List<Object?> get props => [
    loaded,
    language,
    theme,
    deviceName,
    saveFolder,
    saveFolderFailures,
    appVersion,
  ];
}
