import 'dart:ui';

import 'package:collection/collection.dart';
import 'package:diacritic/diacritic.dart';

import 'const.dart';

class TextUtil {
  static final appLocales = APP_LOCALES.map((code) => TextUtil.toLocale(code));
  static final referenceLocales =
      REFERENCE_DEFAULTS.keys.map((code) => TextUtil.toLocale(code));
  static final bibleLocales =
      BIBLE_DEFAULTS.keys.map((code) => TextUtil.toLocale(code));

  static int compareDiacriticInsensitive(String a, String b) =>
      removeDiacritics(a).toLowerCase().compareTo(removeDiacritics(b).toLowerCase());

  static Locale toLocale(String code) {
    final segments = code.split(RegExp(r'[-_]#?'));
    final languageCode =
        segments.firstWhere((segment) => RegExp(r'^[a-z]+$').hasMatch(segment));
    final scriptCode = segments.firstWhereOrNull(
        (segment) => RegExp(r'^[A-Z][a-z]+$').hasMatch(segment));
    final countryCode = segments
        .firstWhereOrNull((segment) => RegExp(r'^[A-Z]+$').hasMatch(segment));
    return Locale.fromSubtags(
        languageCode: languageCode,
        scriptCode: scriptCode ??
            (countryCode == 'CN'
                ? 'Hans'
                : ['HK', 'TW'].contains(countryCode)
                    ? 'Hant'
                    : null),
        countryCode: countryCode);
  }

  static TextDirection textDirection(Locale locale) {
    return RTL_LANGUAGES.contains(locale.languageCode)
        ? TextDirection.rtl
        : TextDirection.ltr;
  }

  static Locale? appLocale(Locale intended) {
    return matchingLocale(appLocales, intended);
  }

  static Locale? bibleLocale(Locale intended) {
    return matchingLocale(bibleLocales, intended);
  }

  static Locale? referenceLocale(Locale intended) {
    return matchingLocale(referenceLocales, intended);
  }

  static Locale? matchingLocale(Iterable<Locale> locales, Locale intended) {
    if (['nn', 'no'].contains(intended.languageCode)) {
      intended = Locale('nb', intended.countryCode);
    }
    return locales.firstWhereOrNull(
            (locale) => localeScriptEqual(locale, intended)) ??
        locales.firstWhereOrNull(
            (locale) => languageScriptEqual(locale, intended)) ??
        locales.firstWhereOrNull((locale) => localeEqual(locale, intended)) ??
        locales.firstWhereOrNull((locale) => languageEqual(locale, intended));
  }

  static bool localeScriptEqual(Locale? a, Locale b) {
    return a != null &&
        a.languageCode == b.languageCode &&
        a.scriptCode == b.scriptCode &&
        a.countryCode == b.countryCode;
  }

  static bool languageScriptEqual(Locale? a, Locale b) {
    return a != null &&
        a.languageCode == b.languageCode &&
        a.scriptCode == b.scriptCode;
  }

  static bool localeEqual(Locale? a, Locale b) {
    return a != null &&
        a.languageCode == b.languageCode &&
        a.countryCode == b.countryCode;
  }

  static bool languageEqual(Locale? a, Locale b) {
    return a != null && a.languageCode == b.languageCode;
  }

  /// Progressive locale lookup: tries full locale, then lang_script, then lang code.
  /// Example: for zh_Hans_CN, tries 'zh_Hans_CN' -> 'zh_Hans' -> 'zh' -> defaultKey
  static V? lookupByLocale<V>(Map<String, V> map, Locale locale, [String? defaultKey]) {
    return map[locale.toString()]
        ?? map['${locale.languageCode}_${locale.scriptCode}']
        ?? map[locale.languageCode]
        ?? (defaultKey != null ? map[defaultKey] : null);
  }

  /// Strips Typogram formatting characters from text
  ///
  /// ```dart
  /// stripTypogramMarking("*bold* _underline_ #italic# ~strike~ [small] > quote");
  /// // Returns: "bold underline italic strike small quote"
  /// ```
  static String stripMarkup(String text) {
    // Remove bold markers: *text* (but not \*text\*)
    text = text.replaceAllMapped(
        RegExp(r'(?<!\\)\*(.*?)(?<!\\)\*', dotAll: true), (Match m) => m.group(1) ?? '');

    // Remove underline markers: _text_ (but not \_text\_)
    text = text.replaceAllMapped(
        RegExp(r'(?<!\\)_(.*?)(?<!\\)_', dotAll: true), (Match m) => m.group(1) ?? '');

    // Remove italic markers: #text# (but not \#text\#)
    text = text.replaceAllMapped(
        RegExp(r'(?<!\\)#(.*?)(?<!\\)#', dotAll: true), (Match m) => m.group(1) ?? '');

    // Remove strikethrough markers: ~text~ (but not \~text\~)
    text = text.replaceAllMapped(
        RegExp(r'(?<!\\)~(.*?)(?<!\\)~', dotAll: true), (Match m) => m.group(1) ?? '');

    // Remove small text markers (verse numbers): [text] (but not \[text\])
    text = text.replaceAllMapped(
        RegExp(r'(?<!\\)\[(.*?)(?<!\\)\]', dotAll: true), (Match m) => m.group(1) ?? '');

    // Remove quote markers: > text or | text or |text (but not \> text or \| text or \|text)
    text = text.replaceAllMapped(
        RegExp(r'^(?<!\\)([>|])(\s+|\S)', multiLine: true),
        (Match m) => m.group(2)?.startsWith(' ') == true ? '' : m.group(2) ?? '');

    // Replace escaped characters with their unescaped versions
    text = text.replaceAll(r'\*', '*');
    text = text.replaceAll(r'\_', '_');
    text = text.replaceAll(r'\#', '#');
    text = text.replaceAll(r'\~', '~');
    text = text.replaceAll(r'\[', '[');
    text = text.replaceAll(r'\]', ']');
    text = text.replaceAll(r'\>', '>');
    text = text.replaceAll(r'\|', '|');
    text = text.replaceAll(r'\-', '-');
    text = text.replaceAll(r'\•', '•');
    text = text.replaceAll(r'\\', '\\');

    return text;
  }

  /// Removes Hebrew vowel points (niqqud) from the given string.
  ///
  /// This method uses a regular expression to match and remove
  /// Hebrew vowel points, which are Unicode characters in the range
  /// U+0591 to U+05C7.
  ///
  /// Example:
  /// ```dart
  /// TextUtil.removeVowels("שָׁלוֹם"); // Returns: "שלום"
  /// ```
  static String removeVowels(String s) {
    return s.replaceAll(RegExp(r'[\u0591-\u05C7]'), '');
  }

  /// Removes Greek polytonic and monotonic diacritics from the given string.
  ///
  /// This method handles characters from:
  /// - Greek Extended Unicode block (U+1F00-U+1FFF): polytonic marks (breathing, accents, iota subscript)
  /// - Standard Greek block with monotonic accents (U+0386, U+0388-U+038A, U+038C, U+038E-U+038F, U+03AC-U+03CE)
  ///
  /// It also removes combining diacritical marks (U+0300-U+036F) which may
  /// appear in decomposed form.
  ///
  /// Example:
  /// ```dart
  /// TextUtil.removeGreekDiacritics("ἐγνώκαμεν"); // Returns: "εγνωκαμεν"
  /// TextUtil.removeGreekDiacritics("καλημέρα"); // Returns: "καλημερα"
  /// ```
  static String removeGreekDiacritics(String s) {
    // First pass: Replace monotonic Greek characters (standard Greek block with accents)
    final withoutMonotonic = s
        .replaceAll('Ά', 'Α').replaceAll('Έ', 'Ε').replaceAll('Ή', 'Η')
        .replaceAll('Ί', 'Ι').replaceAll('Ό', 'Ο').replaceAll('Ύ', 'Υ')
        .replaceAll('Ώ', 'Ω').replaceAll('ά', 'α').replaceAll('έ', 'ε')
        .replaceAll('ή', 'η').replaceAll('ί', 'ι').replaceAll('ό', 'ο')
        .replaceAll('ύ', 'υ').replaceAll('ώ', 'ω').replaceAll('ΐ', 'ι')
        .replaceAll('ΰ', 'υ');

    // Second pass: Replace Greek Extended precomposed characters (U+1F00-U+1FFF)
    // with their base letter equivalents from the Greek block (U+0370-U+03FF)
    final withoutPrecomposed = withoutMonotonic.replaceAllMapped(
      RegExp(r'[\u1F00-\u1FFF]'),
      (match) {
        final code = match.group(0)!.codeUnitAt(0);
        return _greekExtendedToBase[code] ?? match.group(0)!;
      },
    );

    // Third pass: Remove any combining diacritical marks (U+0300-U+036F)
    // This handles decomposed forms and ensures complete normalization
    return withoutPrecomposed.replaceAll(RegExp(r'[\u0300-\u036F]'), '');
  }

  /// Mapping of Greek Extended characters (U+1F00-U+1FFF) to base Greek letters
  static const Map<int, String> _greekExtendedToBase = {
    // Alpha with diacritics (U+1F00-U+1F0F: lowercase, U+1F08-U+1F0F: uppercase)
    0x1F00: 'α', 0x1F01: 'α', 0x1F02: 'α', 0x1F03: 'α',
    0x1F04: 'α', 0x1F05: 'α', 0x1F06: 'α', 0x1F07: 'α',
    0x1F08: 'Α', 0x1F09: 'Α', 0x1F0A: 'Α', 0x1F0B: 'Α',
    0x1F0C: 'Α', 0x1F0D: 'Α', 0x1F0E: 'Α', 0x1F0F: 'Α',

    // Epsilon with diacritics (U+1F10-U+1F15)
    0x1F10: 'ε', 0x1F11: 'ε', 0x1F12: 'ε', 0x1F13: 'ε',
    0x1F14: 'ε', 0x1F15: 'ε',
    0x1F18: 'Ε', 0x1F19: 'Ε', 0x1F1A: 'Ε', 0x1F1B: 'Ε',
    0x1F1C: 'Ε', 0x1F1D: 'Ε',

    // Eta with diacritics (U+1F20-U+1F2F)
    0x1F20: 'η', 0x1F21: 'η', 0x1F22: 'η', 0x1F23: 'η',
    0x1F24: 'η', 0x1F25: 'η', 0x1F26: 'η', 0x1F27: 'η',
    0x1F28: 'Η', 0x1F29: 'Η', 0x1F2A: 'Η', 0x1F2B: 'Η',
    0x1F2C: 'Η', 0x1F2D: 'Η', 0x1F2E: 'Η', 0x1F2F: 'Η',

    // Iota with diacritics (U+1F30-U+1F3F)
    0x1F30: 'ι', 0x1F31: 'ι', 0x1F32: 'ι', 0x1F33: 'ι',
    0x1F34: 'ι', 0x1F35: 'ι', 0x1F36: 'ι', 0x1F37: 'ι',
    0x1F38: 'Ι', 0x1F39: 'Ι', 0x1F3A: 'Ι', 0x1F3B: 'Ι',
    0x1F3C: 'Ι', 0x1F3D: 'Ι', 0x1F3E: 'Ι', 0x1F3F: 'Ι',

    // Omicron with diacritics (U+1F40-U+1F45)
    0x1F40: 'ο', 0x1F41: 'ο', 0x1F42: 'ο', 0x1F43: 'ο',
    0x1F44: 'ο', 0x1F45: 'ο',
    0x1F48: 'Ο', 0x1F49: 'Ο', 0x1F4A: 'Ο', 0x1F4B: 'Ο',
    0x1F4C: 'Ο', 0x1F4D: 'Ο',

    // Upsilon with diacritics (U+1F50-U+1F57)
    0x1F50: 'υ', 0x1F51: 'υ', 0x1F52: 'υ', 0x1F53: 'υ',
    0x1F54: 'υ', 0x1F55: 'υ', 0x1F56: 'υ', 0x1F57: 'υ',
    0x1F59: 'Υ', 0x1F5B: 'Υ', 0x1F5D: 'Υ', 0x1F5F: 'Υ',

    // Omega with diacritics (U+1F60-U+1F6F)
    0x1F60: 'ω', 0x1F61: 'ω', 0x1F62: 'ω', 0x1F63: 'ω',
    0x1F64: 'ω', 0x1F65: 'ω', 0x1F66: 'ω', 0x1F67: 'ω',
    0x1F68: 'Ω', 0x1F69: 'Ω', 0x1F6A: 'Ω', 0x1F6B: 'Ω',
    0x1F6C: 'Ω', 0x1F6D: 'Ω', 0x1F6E: 'Ω', 0x1F6F: 'Ω',

    // Vowels with acute and grave accents (U+1F70-U+1F7F)
    0x1F70: 'α', 0x1F71: 'α', 0x1F72: 'ε', 0x1F73: 'ε',
    0x1F74: 'η', 0x1F75: 'η', 0x1F76: 'ι', 0x1F77: 'ι',
    0x1F78: 'ο', 0x1F79: 'ο', 0x1F7A: 'υ', 0x1F7B: 'υ',
    0x1F7C: 'ω', 0x1F7D: 'ω',

    // Alpha with iota subscript (U+1F80-U+1F8F)
    0x1F80: 'α', 0x1F81: 'α', 0x1F82: 'α', 0x1F83: 'α',
    0x1F84: 'α', 0x1F85: 'α', 0x1F86: 'α', 0x1F87: 'α',
    0x1F88: 'Α', 0x1F89: 'Α', 0x1F8A: 'Α', 0x1F8B: 'Α',
    0x1F8C: 'Α', 0x1F8D: 'Α', 0x1F8E: 'Α', 0x1F8F: 'Α',

    // Eta with iota subscript (U+1F90-U+1F9F)
    0x1F90: 'η', 0x1F91: 'η', 0x1F92: 'η', 0x1F93: 'η',
    0x1F94: 'η', 0x1F95: 'η', 0x1F96: 'η', 0x1F97: 'η',
    0x1F98: 'Η', 0x1F99: 'Η', 0x1F9A: 'Η', 0x1F9B: 'Η',
    0x1F9C: 'Η', 0x1F9D: 'Η', 0x1F9E: 'Η', 0x1F9F: 'Η',

    // Omega with iota subscript (U+1FA0-U+1FAF)
    0x1FA0: 'ω', 0x1FA1: 'ω', 0x1FA2: 'ω', 0x1FA3: 'ω',
    0x1FA4: 'ω', 0x1FA5: 'ω', 0x1FA6: 'ω', 0x1FA7: 'ω',
    0x1FA8: 'Ω', 0x1FA9: 'Ω', 0x1FAA: 'Ω', 0x1FAB: 'Ω',
    0x1FAC: 'Ω', 0x1FAD: 'Ω', 0x1FAE: 'Ω', 0x1FAF: 'Ω',

    // Standalone alpha with accents (U+1FB0-U+1FBC)
    0x1FB0: 'α', 0x1FB1: 'α', 0x1FB2: 'α', 0x1FB3: 'α',
    0x1FB4: 'α', 0x1FB6: 'α', 0x1FB7: 'α',
    0x1FB8: 'Α', 0x1FB9: 'Α', 0x1FBA: 'Α', 0x1FBB: 'Α',
    0x1FBC: 'Α',

    // Standalone eta with accents (U+1FC2-U+1FC4, U+1FC6-U+1FCC)
    0x1FC2: 'η', 0x1FC3: 'η', 0x1FC4: 'η',
    0x1FC6: 'η', 0x1FC7: 'η',
    0x1FC8: 'Ε', 0x1FC9: 'Ε', 0x1FCA: 'Η', 0x1FCB: 'Η',
    0x1FCC: 'Η',

    // Standalone iota with accents (U+1FD0-U+1FDB)
    0x1FD0: 'ι', 0x1FD1: 'ι', 0x1FD2: 'ι', 0x1FD3: 'ι',
    0x1FD6: 'ι', 0x1FD7: 'ι',
    0x1FD8: 'Ι', 0x1FD9: 'Ι', 0x1FDA: 'Ι', 0x1FDB: 'Ι',

    // Standalone upsilon with accents (U+1FE0-U+1FEC)
    0x1FE0: 'υ', 0x1FE1: 'υ', 0x1FE2: 'υ', 0x1FE3: 'υ',
    0x1FE4: 'ρ', 0x1FE5: 'ρ', 0x1FE6: 'υ', 0x1FE7: 'υ',
    0x1FE8: 'Υ', 0x1FE9: 'Υ', 0x1FEA: 'Υ', 0x1FEB: 'Υ',
    0x1FEC: 'Ρ',

    // Standalone omega with accents (U+1FF2-U+1FF4, U+1FF6-U+1FFC)
    0x1FF2: 'ω', 0x1FF3: 'ω', 0x1FF4: 'ω',
    0x1FF6: 'ω', 0x1FF7: 'ω',
    0x1FF8: 'Ο', 0x1FF9: 'Ο', 0x1FFA: 'Ω', 0x1FFB: 'Ω',
    0x1FFC: 'Ω',
  };
}
