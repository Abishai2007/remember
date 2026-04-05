/// Converts between Western digits, Hebrew gematria, and Arabic-Indic numerals.
class Numerals {
  Numerals._();

  // Hebrew letter values
  static const _hebrewUnits = {
    1: 'א', 2: 'ב', 3: 'ג', 4: 'ד', 5: 'ה',
    6: 'ו', 7: 'ז', 8: 'ח', 9: 'ט',
  };
  static const _hebrewTens = {
    10: 'י', 20: 'כ', 30: 'ל', 40: 'מ', 50: 'נ',
    60: 'ס', 70: 'ע', 80: 'פ', 90: 'צ',
  };
  static const _hebrewHundreds = {
    100: 'ק', 200: 'ר', 300: 'ש', 400: 'ת',
  };

  // Reverse: Hebrew letter → value
  static final _hebrewValues = <String, int>{
    for (final e in _hebrewUnits.entries) e.value: e.key,
    for (final e in _hebrewTens.entries) e.value: e.key,
    for (final e in _hebrewHundreds.entries) e.value: e.key,
  };

  // Arabic-Indic ↔ Western mapping
  static const _arabicIndicDigits = '٠١٢٣٤٥٦٧٨٩';
  static const _westernDigits = '0123456789';

  static const geresh = '׳';   // U+05F3
  static const gershayim = '״'; // U+05F4

  /// Regex pattern string for matching a number in a verse reference.
  /// Returns a pattern appropriate for the given language code.
  /// - 'he': gematria (Hebrew letters with geresh/gershayim)
  /// - 'ar': Arabic-Indic digits
  /// - other: Western digits
  static String digitPattern(String? langCode) {
    switch (langCode) {
      case 'he':
        // Match either:
        // - single Hebrew letter + geresh: א׳
        // - multiple Hebrew letters with gershayim before last: כ״ג
        return r'(?:[א-ת]׳|[א-ת]+״[א-ת])';
      case 'ar':
        return r'[٠-٩]+';
      default:
        return r'\d+';
    }
  }

  // Cached compiled RegExp per language code
  static final _digitRegExpCache = <String?, RegExp>{};

  /// Returns a cached compiled [RegExp] for the digit pattern of [langCode].
  static RegExp digitRegExp(String? langCode) {
    return _digitRegExpCache.putIfAbsent(
        langCode, () => RegExp(digitPattern(langCode)));
  }

  /// Converts a numeral string (Western, gematria, or Arabic-Indic) to int.
  /// Returns 0 if the string cannot be parsed.
  static int toInt(String s) {
    if (s.isEmpty) return 0;

    // Try Western digits first
    final western = int.tryParse(s);
    if (western != null) return western;

    // Try Arabic-Indic
    if (_isArabicIndic(s)) {
      return int.tryParse(toWestern(s)) ?? 0;
    }

    // Try Hebrew gematria
    return _parseGematria(s);
  }

  /// Converts an integer to Hebrew gematria notation with geresh/gershayim.
  /// Returns empty string for n <= 0.
  static String toHebrew(int n) {
    if (n <= 0) return '';

    var letters = '';
    var remaining = n;

    // Special cases: 15 and 16 (avoid divine name)
    // Handle these at the tens+units level, not at the top level
    // So we decompose hundreds first, then check for 15/16 in remainder

    // Hundreds (can repeat ת for 500+)
    while (remaining >= 400) {
      letters += _hebrewHundreds[400]!;
      remaining -= 400;
    }
    if (remaining >= 100) {
      letters += _hebrewHundreds[(remaining ~/ 100) * 100]!;
      remaining = remaining % 100;
    }

    // Special cases for 15 and 16
    if (remaining == 15) {
      letters += 'טו';
      remaining = 0;
    } else if (remaining == 16) {
      letters += 'טז';
      remaining = 0;
    } else {
      // Tens
      if (remaining >= 10) {
        letters += _hebrewTens[(remaining ~/ 10) * 10]!;
        remaining = remaining % 10;
      }
      // Units
      if (remaining > 0) {
        letters += _hebrewUnits[remaining]!;
        remaining = 0;
      }
    }

    // Add punctuation
    if (letters.length == 1) {
      return '$letters$geresh';
    } else {
      // Insert gershayim before the last letter
      return '${letters.substring(0, letters.length - 1)}$gershayim${letters[letters.length - 1]}';
    }
  }

  /// Converts a Western digit string to Arabic-Indic numerals.
  static String toArabicIndic(String s) {
    final buf = StringBuffer();
    for (final c in s.split('')) {
      final i = _westernDigits.indexOf(c);
      buf.write(i >= 0 ? _arabicIndicDigits[i] : c);
    }
    return buf.toString();
  }

  /// Converts any numeral string (gematria or Arabic-Indic) to Western digits.
  static String toWestern(String s) {
    if (s.isEmpty) return s;

    // Arabic-Indic → Western
    if (_isArabicIndic(s)) {
      final buf = StringBuffer();
      for (final c in s.split('')) {
        final i = _arabicIndicDigits.indexOf(c);
        buf.write(i >= 0 ? _westernDigits[i] : c);
      }
      return buf.toString();
    }

    // Gematria → Western
    final value = _parseGematria(s);
    return value > 0 ? value.toString() : s;
  }

  /// Parses Hebrew gematria to int. Returns 0 if not valid gematria.
  /// Requires geresh or gershayim to be present.
  static int _parseGematria(String s) {
    if (!s.contains(geresh) && !s.contains(gershayim)) return 0;

    // Strip geresh and gershayim
    final letters = s.replaceAll(geresh, '').replaceAll(gershayim, '');
    if (letters.isEmpty) return 0;

    var sum = 0;
    for (final c in letters.split('')) {
      final value = _hebrewValues[c];
      if (value == null) return 0; // Not a valid gematria letter
      sum += value;
    }
    return sum;
  }

  /// Checks if a string contains Arabic-Indic digits.
  static bool _isArabicIndic(String s) {
    return s.split('').any((c) => _arabicIndicDigits.contains(c));
  }
}
