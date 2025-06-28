import 'dart:ui';

import 'const.dart';
import 'package:collection/collection.dart';

class TextUtil {
  static final appLocales = APP_LOCALES.map((code) => TextUtil.toLocale(code));
  static final referenceLocales =
      REFERENCE_DEFAULTS.keys.map((code) => TextUtil.toLocale(code));
  static final bibleLocales =
      BIBLE_DEFAULTS.keys.map((code) => TextUtil.toLocale(code));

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
}
