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

  group('stripMarkup', () {
    test('removes bold markers', () {
      expect(TextUtil.stripMarkup('*bold*'), 'bold');
    });

    test('removes underline markers', () {
      expect(TextUtil.stripMarkup('_underline_'), 'underline');
    });

    test('removes italic markers', () {
      expect(TextUtil.stripMarkup('#italic#'), 'italic');
    });

    test('removes strikethrough markers', () {
      expect(TextUtil.stripMarkup('~strike~'), 'strike');
    });

    test('removes small text markers (verse numbers)', () {
      expect(TextUtil.stripMarkup('[3]'), '3');
    });

    test('removes quote markers with > ', () {
      expect(TextUtil.stripMarkup('> quote'), 'quote');
    });

    test('removes quote markers with | ', () {
      expect(TextUtil.stripMarkup('| quote'), 'quote');
    });

    test('preserves escaped characters', () {
      expect(TextUtil.stripMarkup(r'\*not bold\*'), '*not bold*');
    });

    test('handles mixed formatting', () {
      expect(TextUtil.stripMarkup('*bold* and _underline_ and #italic#'),
          'bold and underline and italic');
    });

    test('handles adjacent markers', () {
      expect(TextUtil.stripMarkup('*bold*_underline_'), 'boldunderline');
    });

    test('empty string returns empty', () {
      expect(TextUtil.stripMarkup(''), '');
    });

    test('text with no markup passes through unchanged', () {
      expect(TextUtil.stripMarkup('plain text'), 'plain text');
    });
  });

  group('removeVowels', () {
    test('removes Hebrew niqqud', () {
      expect(TextUtil.removeVowels('שָׁלוֹם'), 'שלום');
    });

    test('text without niqqud unchanged', () {
      expect(TextUtil.removeVowels('שלום'), 'שלום');
    });

    test('mixed Hebrew/Latin text only removes Hebrew marks', () {
      expect(TextUtil.removeVowels('שָׁלוֹם hello'), 'שלום hello');
    });

    test('empty string', () {
      expect(TextUtil.removeVowels(''), '');
    });
  });

  group('removeGreekDiacritics', () {
    test('removes monotonic accents', () {
      expect(TextUtil.removeGreekDiacritics('καλημέρα'), 'καλημερα');
    });

    test('removes polytonic/breathing marks', () {
      expect(TextUtil.removeGreekDiacritics('ἐγνώκαμεν'), 'εγνωκαμεν');
    });

    test('removes uppercase monotonic accents', () {
      expect(TextUtil.removeGreekDiacritics('Ά'), 'Α');
      expect(TextUtil.removeGreekDiacritics('Έ'), 'Ε');
      expect(TextUtil.removeGreekDiacritics('Ώ'), 'Ω');
    });

    test('handles iota subscript range', () {
      // U+1F80 = alpha with smooth breathing and iota subscript
      expect(TextUtil.removeGreekDiacritics('\u1F80'), 'α');
      expect(TextUtil.removeGreekDiacritics('\u1FA0'), 'ω');
    });

    test('handles rho with breathing marks', () {
      // U+1FE4 = rho with smooth breathing, U+1FE5 = rho with rough breathing
      expect(TextUtil.removeGreekDiacritics('\u1FE4'), 'ρ');
      expect(TextUtil.removeGreekDiacritics('\u1FE5'), 'ρ');
    });

    test('mixed Greek/Latin text', () {
      expect(TextUtil.removeGreekDiacritics('hello καλημέρα world'),
          'hello καλημερα world');
    });

    test('text without diacritics unchanged', () {
      expect(TextUtil.removeGreekDiacritics('αβγδ'), 'αβγδ');
    });
  });

  group('compareDiacriticInsensitive', () {
    test('café vs cafe are equal', () {
      expect(TextUtil.compareDiacriticInsensitive('café', 'cafe'), 0);
    });

    test('case insensitive comparison', () {
      expect(TextUtil.compareDiacriticInsensitive('ABC', 'abc'), 0);
    });

    test('ordering preserved for non-equal strings', () {
      final result = TextUtil.compareDiacriticInsensitive('apple', 'banana');
      expect(result, lessThan(0));
    });
  });
}
