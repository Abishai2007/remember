import '../util/numerals.dart';
import '../util/verse_util.dart';

class Book {
  final String? key;
  final int index;
  final String? name;
  final String? spokenName;
  final String? languageCode;
  final RegExp pattern;

  Book(this.key, this.index, this.name, this.spokenName, String? patternKey,
      {this.languageCode})
      : pattern = _createPattern(patternKey, name, languageCode);

  static RegExp _createPattern(
      String? patternKey, String? name, String? langCode) {
    final keyPart = patternKey?.toLowerCase() ?? '';
    final namePart = name?.toLowerCase() ?? '';

    // Build a number pattern that matches locale-native numerals + Western fallback
    final localeDigits = Numerals.digitPattern(langCode);
    final numPattern =
        langCode == 'he' || langCode == 'ar' ? '($localeDigits|\\d+)' : '\\d+';

    // Build the pattern with proper anchoring
    // Support both chapter:verse delimiters, verse range delimiters, and verse subdivisions
    return RegExp(r'^(' +
        keyPart +
        r'\.?|' +
        namePart +
        r')\s*(?=' +
        numPattern +
        r'\s*(' +
        VerseUtil.delimiter +
        r'|' +
        VerseUtil.rangeDelimiter +
        r'|' +
        VerseUtil.subdivisionChars +
        r'?\s*(' +
        VerseUtil.rangeDelimiter +
        r'|$)' +
        r'))');
  }
}