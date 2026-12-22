import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';

final class _Constants {
  static const languageEn = 'en';
  static const languageUk = 'uk';
}

final class AppLanguages {
  static List<String> supportedLocalization = [
    AppLanguageCode.en.code(),
    AppLanguageCode.ua.code(),
  ];
}

enum AppLanguageCode {
  en,
  ua;

  static AppLanguageCode fromCode(String code) {
    switch (code) {
      case 'en':
        return AppLanguageCode.en;
      case 'uk':
        return AppLanguageCode.ua;

      default:
        return AppLanguageCode.en;
    }
  }

  static bool isEnLocale(String locale) {
    return AppLanguageCode.fromCode(locale) == AppLanguageCode.en;
  }

  String code() {
    switch (this) {
      case AppLanguageCode.en:
        return _Constants.languageEn;
      case AppLanguageCode.ua:
        return _Constants.languageUk;
    }
  }
}

extension AppLanguagesCheck on AppLanguageCode {
  bool isEn() => this == AppLanguageCode.en;
  bool isUa() => this == AppLanguageCode.ua;
}

extension AppLanguagePresentation on AppLanguageCode {
  String flag() {
    switch (this) {
      case AppLanguageCode.en:
        return '🇬🇧';
      case AppLanguageCode.ua:
        return '🇺🇦';
    }
  }

  String nativeName() {
    switch (this) {
      case AppLanguageCode.en:
        return 'English';
      case AppLanguageCode.ua:
        return 'Українська';
    }
  }

  String shortLabel() {
    switch (this) {
      case AppLanguageCode.en:
        return 'EN';
      case AppLanguageCode.ua:
        return 'UA';
    }
  }
}

extension AppLanguageCurrent on BuildContext {
  AppLanguageCode currentLanguage() {
    final localeCode = Locales.selectedLocale.languageCode;
    final lang = AppLanguageCode.fromCode(localeCode);
    return lang;
  }
}
