import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:app_core/app_core.dart';

void main() {
  group('lookupByLocale', () {
    final testMap = {
      'en': 'English',
      'zh_Hans_CN': 'Simplified Chinese',
      'zh_Hant_TW': 'Traditional Chinese Taiwan',
      'zh_Hant_HK': 'Traditional Chinese Hong Kong',
      'de': 'German',
    };

    test('finds exact match for full locale', () {
      final locale = const Locale.fromSubtags(
          languageCode: 'zh', scriptCode: 'Hans', countryCode: 'CN');
      expect(TextUtil.lookupByLocale(testMap, locale), 'Simplified Chinese');
    });

    test('falls back to lang_script when full locale not found', () {
      // zh_Hans_SG not in map, should fall back to zh_Hans (also not there), then zh
      final locale = const Locale.fromSubtags(
          languageCode: 'zh', scriptCode: 'Hans', countryCode: 'SG');
      // zh_Hans_SG -> zh_Hans -> zh (not found) -> null
      expect(TextUtil.lookupByLocale(testMap, locale), isNull);
    });

    test('falls back to languageCode when lang_script not found', () {
      final locale = const Locale('de', 'AT'); // German Austria
      // de_AT -> de_null -> de (found!)
      expect(TextUtil.lookupByLocale(testMap, locale), 'German');
    });

    test('falls back to defaultKey when no match found', () {
      final locale = const Locale('fr'); // French not in map
      expect(TextUtil.lookupByLocale(testMap, locale, 'en'), 'English');
    });

    test('returns null when no match and no defaultKey', () {
      final locale = const Locale('fr');
      expect(TextUtil.lookupByLocale(testMap, locale), isNull);
    });

    test('simple locale finds languageCode directly', () {
      final locale = const Locale('en');
      expect(TextUtil.lookupByLocale(testMap, locale), 'English');
    });

    test('works with REFERENCE_DEFAULTS for Chinese', () {
      final locale = const Locale.fromSubtags(
          languageCode: 'zh', scriptCode: 'Hans', countryCode: 'CN');
      final result = TextUtil.lookupByLocale(REFERENCE_DEFAULTS, locale, 'en');
      expect(result, '约一3：16-18');
    });

    test('works with BIBLE_DEFAULTS for Chinese', () {
      final locale = const Locale.fromSubtags(
          languageCode: 'zh', scriptCode: 'Hans', countryCode: 'CN');
      final result = TextUtil.lookupByLocale(BIBLE_DEFAULTS, locale, 'en');
      expect(result?.bibleDefault, 'CNVS');
    });
  });

  group('Locale Transformations', () {
    final data = <String, Locale>{
      'zh_CN_#Hans': const Locale.fromSubtags(
          languageCode: 'zh', scriptCode: 'Hans', countryCode: 'CN'),
      'zh-CN-Hans': const Locale.fromSubtags(
          languageCode: 'zh', scriptCode: 'Hans', countryCode: 'CN'),
      'zh_CN_Hans': const Locale.fromSubtags(
          languageCode: 'zh', scriptCode: 'Hans', countryCode: 'CN'),
      'zh_Hans_CN': const Locale.fromSubtags(
          languageCode: 'zh', scriptCode: 'Hans', countryCode: 'CN'),
      'zh_CN': const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans', countryCode: 'CN'),
      'zh_HK': const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant', countryCode: 'HK'),
      'zh_TW': const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant', countryCode: 'TW'),
      'zh_Hans': const Locale.fromSubtags(
        languageCode: 'zh',
        scriptCode: 'Hans',
      ),
      'zh': const Locale.fromSubtags(languageCode: 'zh'),
    };
    data.forEach((input, expected) {
      test("Should parse locales correctly: $input", () {
        expect(TextUtil.toLocale(input), expected);
      });
    });
  });
}
