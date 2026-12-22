import 'package:flutter_test/flutter_test.dart';
import 'package:ac_utils/ac_utils.dart';

void main() {
  group('AppLanguageCode', () {
    test('maps supported locale codes and falls back to English', () {
      expect(AppLanguageCode.fromCode('en'), AppLanguageCode.en);
      expect(AppLanguageCode.fromCode('uk'), AppLanguageCode.ua);
      expect(AppLanguageCode.fromCode('unknown'), AppLanguageCode.en);
      expect(AppLanguageCode.en.code(), 'en');
      expect(AppLanguageCode.ua.code(), 'uk');
    });

    test('identifies English and Ukrainian presentation values', () {
      expect(AppLanguageCode.isEnLocale('en'), isTrue);
      expect(AppLanguageCode.isEnLocale('uk'), isFalse);
      expect(AppLanguageCode.en.nativeName(), 'English');
      expect(AppLanguageCode.ua.nativeName(), 'Українська');
      expect(AppLanguageCode.en.shortLabel(), 'EN');
      expect(AppLanguageCode.ua.shortLabel(), 'UA');
      expect(AppLanguageCode.en.flag(), '🇬🇧');
      expect(AppLanguageCode.ua.flag(), '🇺🇦');
    });
  });
}
