import '../util/verse_util.dart';

class Book {
  final String? key;
  final int index;
  final String? name;
  final String? spokenName;
  final RegExp pattern;

  Book(this.key, this.index, this.name, this.spokenName, String? patternKey)
      : pattern = _createPattern(patternKey, name);

  static RegExp _createPattern(String? patternKey, String? name) {
    final keyPart = patternKey?.toLowerCase() ?? '';
    final namePart = name?.toLowerCase() ?? '';
    
    // Build the pattern with proper anchoring
    // Support both chapter:verse delimiters, verse range delimiters, and verse subdivisions
    return RegExp(r'^(' +
        keyPart +
        r'\.?|' +
        namePart +
        r')\s*(?=\d+\s*(' +
        VerseUtil.delimiter +
        r'|' +
        VerseUtil.rangeDelimiter +
        r'|' + VerseUtil.subdivisionChars + r'?\s*(' + VerseUtil.rangeDelimiter + r'|$)' +  // Allow subdivision followed by range delimiter or end
        r'))');
  }
}