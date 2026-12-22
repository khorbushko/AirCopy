part of '../main.dart';

Future<void> _registerLocalization(ACAppSettingsRepository repository) async {
  await Locales.init(AppLanguages.supportedLocalization);
  // flutter_locales starts in its first language; ours follows the system
  // until the user picks one.
  final language = await repository.currentLanguage;
  await PreferenceUtils.instance.setLocale(language.code());
}
