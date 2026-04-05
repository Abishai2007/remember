import 'package:app_core/app_core.dart';
import 'package:flutter/cupertino.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/tiny_segmenter.dart';

// RegExp:
// (?<!y)x    negative lookbehind
// x(?!y)     negative lookahead
// \p{P}      any kind of punctuation character (unicode: true)
// \p{Letter} unicode letter (without numbers, unicode: true)

// Chinese:
// Block                                   Range       Comment
// --------------------------------------- ----------- ----------------------------------------------------
// CJK Unified Ideographs                  4E00-9FFF   Common
// CJK Unified Ideographs Extension A      3400-4DBF   Rare
// CJK Unified Ideographs Extension B      20000-2A6DF Rare, historic
// CJK Unified Ideographs Extension C      2A700–2B73F Rare, historic
// CJK Unified Ideographs Extension D      2B740–2B81F Uncommon, some in current use
// CJK Unified Ideographs Extension E      2B820–2CEAF Rare, historic
// CJK Compatibility Ideographs            F900-FAFF   Duplicates, unifiable variants, corporate characters
// CJK Compatibility Ideographs Supplement 2F800-2FA1F Unifiable variants
// CJK Symbols and Punctuation             3000-303F

class TextService {
  static final TextService _instance = TextService._internal();
  final ja = TinySegmenter();

  // Languages that use comma as chapter:verse separator
  static const _commaLanguages = {'da', 'de', 'he'};

  // Languages that use period as chapter:verse separator
  static const _periodLanguages = {'fr'};

  //static final delimiter = RegExp(r'(?<!^\p{P})\s+(?!\p{P}+(\s+|$))', unicode: true);
  @visibleForTesting
  static final wordDelimiterEn =
      RegExp(r'(?<=[\p{Letter}\d].*(\s+|—))(?<!\s—)(?=\S*[\p{Letter}\d])', unicode: true);
  @visibleForTesting
  static final wordDelimiterZh = RegExp(
      r'(?<=[\u3400-\u4DBF\u4E00-\u9FFF\d].*\s*)(?=[\u3000-\u303F]*[\u3400-\u4DBF\u4E00-\u9FFF\d])',
      unicode: true);
  @visibleForTesting
  static final lineBreak =
      RegExp(r'(\r\n|\n|\x0b|\f|\r|\x85|\u2028|\u2029)', unicode: true);
  static final lineDelimiter = RegExp(r'(?<=\n+)(?=.*\S)', unicode: true);
  @visibleForTesting
  static final referenceDelimiterEn = RegExp(
      r'((?<=\d[\p{P}\s]+)(?=[\p{Letter}\d])|(?<=[\p{Letter}\d].*\s+)(?=\S*[\p{Letter}\d]))',
      unicode: true); // todo: separate book from chapter in zh
  @visibleForTesting
  static final referenceDelimiterZh = RegExp(
      r'((?<=\d[\u3000-\u303F\s]+)(?=[\u3400-\u4DBF\u4E00-\u9FFF\d])|(?<=[\u3400-\u4DBF\u4E00-\u9FFF\d].*\s*)(?=[\u3000-\u303F]*[\u3000-\u303F]*[\u3400-\u4DBF\u4E00-\u9FFF\d]))',
      unicode: true); // todo: separate book from chapter in zh

  // todo: make language dependent, e.g. inject localized TextService using Provider
  final language = 'en';

  factory TextService() {
    return _instance;
  }

  TextService._internal();

  /// Splits the given text into lines based on the line delimiter.
  ///
  /// This method uses the `lineDelimiter` regular expression to split the input
  /// text into a list of lines.
  List<String> lines(String text) {
    return text.replaceAll(lineBreak, '\n').split(lineDelimiter);
  }

  /// Splits the given text into words based on the word delimiter.
  ///
  /// \return A list of lists, where each inner list contains the words of a line.
  List<List<String>> words(String text) {
    return lines(text).map((line) => splitText(line)).toList();
  }

  @visibleForTesting
  List<String> splitText(String text) {
    return languageCode == 'ja' ? (_splitJa(text)) : text.split(wordDelimiter);
  }

  /// Splits the given reference into parts based on the reference delimiter.
  ///
  /// This method uses the `referenceDelimiter` regular expression to split the input
  /// reference into a list of parts.
  ///
  /// \return A list of strings representing the parts of the reference.
  List<String> splitReference(String reference) {
    return languageCode == 'ja'
        ? _splitJa(reference)
        : reference.trim().split(referenceDelimiter);
  }

  List<String> _splitJa(String text) {
    return ja.tokenize(text).fold(<String>[], (tokens, item) {
      if (tokens.isNotEmpty &&
          (RegExp(r'^[\p{P}\s]+$', unicode: true).hasMatch(item) ||
              RegExp(r'^[0-9]+$').hasMatch(tokens.last) &&
                  RegExp(r'^[0-9]+$').hasMatch(item))) {
        tokens.last += item;
      } else if (!RegExp(r'^\s+$').hasMatch(item)) {
        tokens.add(item);
      }
      return tokens;
    });
  }

  /// Converts a list of lines and a starting position into a text string.
  String wordsToText(List<List<String>> lines, Pos start, bool tillEndOfLine) {
    if (tillEndOfLine) {
      return lines[start.line].sublist(start.word).join();
    } else {
      return lines[start.line][start.word];
    }
  }

  /// Strips punctuation from the given word.
  ///
  /// This method removes leading and trailing punctuation characters
  /// from the input word and returns the cleaned word. If the result
  /// is empty, it returns a string with three spaces.
  String stripPunctuation(String word) {
    final result = word
        .toLowerCase()
        .replaceAll(RegExp(r'^[\p{P}\s]+', unicode: true), '')
        .replaceAll(RegExp(r'[\p{P}\s]+$', unicode: true), '');
    return result.isEmpty ? '   ' : result;
  }

  /// Strips line breaks from the given word.
  ///
  /// This method removes all newline (`\n`) and carriage return (`\r`) characters
  /// from the input word and returns the cleaned word.
  String stripLinebreaks(String word) {
    return word.replaceAll(RegExp('[\n\r]+'), '');
  }

  int punctuationBefore(String word) {
    return RegExp(r'^\p{P}+([^\S\n\r]+|(?=[\p{Letter}\d]))', unicode: true)
            .firstMatch(word)
            ?.group(0)
            ?.length ??
        0;
  }

  int punctuationAfter(String word) {
    return RegExp(r'((?<=(\s|^))(\p{P}+\s*)|(?<=[\p{Letter}\d])[\p{P}\s]+)$',
                unicode: true)
            .firstMatch(word)
            ?.group(0)
            ?.length ??
        0;
  }

  Pos lastPos(List<List<String>> lines) {
    return Pos(lines.length - 1, lines[lines.length - 1].length - 1);
  }

  List<List<bool>> wordsToMarks(List<List<String>> lines) {
    final List<List<bool>> marks = [];
    for (var i = 0; i < lines.length; i++) {
      final line = <bool>[];
      for (var j = 0; j < lines[i].length; j++) {
        line.add(false);
      }
      marks.add(line);
    }
    return marks;
  }

  List<List<T>> copyItems<T>(List<List<T>> rows) {
    return rows.map((row) => [...row]).toList();
  }

  int countWordsOfText(String? text) {
    return countWordsOfRows(words(text!));
  }

  int countWordsOfRows(List<List<String>> rows) {
    return rows.fold(0, (count, row) => count + row.length);
  }

  int countMarks(List<List<bool>> rows) {
    return rows.fold(
        0,
        (count, line) =>
            count + line.fold(0, ((count, mark) => mark ? count + 1 : count)));
  }

  bool startsWith(String word, String letters) {
    if (letters.isEmpty) return false;

    // Normalize both strings: strip punctuation and lowercase
    final normalizedWord = stripPunctuation(word).toLowerCase();
    final normalizedLetters = letters.toLowerCase();

    // Apply language-aware diacritic removal
    final String cleanWord;
    final String cleanLetters;

    if (languageCode == 'el') {
      // Greek: use Greek polytonic diacritic removal
      cleanWord = TextUtil.removeGreekDiacritics(normalizedWord);
      cleanLetters = TextUtil.removeGreekDiacritics(normalizedLetters);
    } else {
      // Other languages: use standard Latin diacritic removal
      cleanWord = removeDiacritics(normalizedWord);
      cleanLetters = removeDiacritics(normalizedLetters);
    }

    return cleanWord.startsWith(cleanLetters);
  }

  /// Returns the beginning of the given text.
  ///
  /// If the text contains unclosed Small [ or Reference { markers,
  /// they will be closed before adding the ellipsis.
  /// If the first line has 5 or fewer words, words from subsequent lines
  /// will be added until we have more than 5 words or run out of lines.
  String beginning(String text) {
    final allLines = lines(text);
    if (allLines.isEmpty) return '';

    // Collect words from multiple lines if needed
    List<String> collectedWords = [];
    int lineIndex = 0;

    // Keep adding words from lines until we have more than 5 words or run out of lines
    // ANR Prevention: This loop is bounded by allLines.length and breaks early at 5 words
    while (collectedWords.length <= 5 && lineIndex < allLines.length) {
      final lineWords = splitText(allLines[lineIndex]);
      collectedWords.addAll(lineWords);
      lineIndex++;
    }

    String result;

    switch (collectedWords.length) {
      case > 5:
        result = collectedWords.getRange(0, 3).join();
        break;
      case > 3:
        result = collectedWords.getRange(0, 2).join();
        break;
      case > 1:
        result = collectedWords.first;
        break;
      case 1:
        String word = collectedWords.first;
        // Simple combined check for formatted single characters
        result = _getFormattedFirstChar(word);
        break;
      default:
        return '';
    }

    // Check for unclosed Small [ markers
    int openSmallBrackets = result.split('[').length - result.split(']').length;
    if (openSmallBrackets > 0) {
      result += ']' * openSmallBrackets;
    }

    // Check for unclosed Reference { markers
    int openReferenceBraces = result.split('{').length - result.split('}').length;
    if (openReferenceBraces > 0) {
      result += '}' * openReferenceBraces;
    }

    return '$result…';
  }

  /// Returns the first character of a word, preserving any formatting markers
  /// Handles all official Typogram markers
  String _getFormattedFirstChar(String word) {
    if (word.isEmpty) return '';

    // Handle bullet markers: '- text', '•text', '-text', '• text'
    if (word.startsWith('-') || word.startsWith('•')) {
      // If it's just the marker, return it as-is
      if (word.length == 1) return word;

      // Check if there's a space after the marker
      bool hasSpace = word.length > 1 && word[1] == ' ';
      int contentStart = hasSpace ? 2 : 1;

      // If the content after bullet/space is formatted text
      if (contentStart < word.length && '*#_~[{'.contains(word[contentStart])) {
        // Preserve the bullet+space and get the first formatted character
        String prefix = word.substring(0, contentStart);
        String remainingText = word.substring(contentStart);
        String formattedChar = _getFormattedFirstCharInternal(remainingText);
        return prefix + formattedChar;
      }

      // Simple case with no formatting: "- text" -> "- t" or "•text" -> "•t"
      if (contentStart < word.length) {
        return word.substring(0, contentStart) + word.substring(contentStart, contentStart + 1);
      }

      return word; // Just the marker with nothing after it
    }

    // Handle quote markers: '> text', '| text', '|text', '>text'
    if (word.startsWith('>') || word.startsWith('|')) {
      // If it's just the marker, return it as-is
      if (word.length == 1) return word;

      // Check if there's a space after the marker
      bool hasSpace = word.length > 1 && word[1] == ' ';
      int contentStart = hasSpace ? 2 : 1;

      // If the content after quote/space is formatted text
      if (contentStart < word.length && '*#_~[{'.contains(word[contentStart])) {
        // Preserve the quote+space and get the first formatted character
        String prefix = word.substring(0, contentStart);
        String remainingText = word.substring(contentStart);
        String formattedChar = _getFormattedFirstCharInternal(remainingText);
        return prefix + formattedChar;
      }

      // Simple case with no formatting: "> text" -> "> t" or "|text" -> "|t"
      if (contentStart < word.length) {
        return word.substring(0, contentStart) + word.substring(contentStart, contentStart + 1);
      }

      return word; // Just the marker with nothing after it
    }

    // Handle standard formatting markers
    return _getFormattedFirstCharInternal(word);
  }

  /// Internal helper to process formatting markers
  String _getFormattedFirstCharInternal(String word) {
    if (word.isEmpty) return '';

    // Find the first character that's not a formatting marker
    // ANR Prevention: This loop is bounded by word.length (single word, typically short)
    int contentStart = 0;
    while (contentStart < word.length && '*#_~[{'.contains(word[contentStart])) {
      contentStart++;
    }

    if (contentStart >= word.length) {
      return word.substring(0, 1); // All markers, just return the first one
    }

    // Get all opening markers
    String openingMarkers = word.substring(0, contentStart);

    // Get the first actual character
    String firstChar = word.substring(contentStart, contentStart + 1);

    // Determine closing markers (in reverse order of opening markers)
    String closingMarkers = '';
    for (int i = openingMarkers.length - 1; i >= 0; i--) {
      switch (openingMarkers[i]) {
        case '*': closingMarkers += '*'; break;
        case '#': closingMarkers += '#'; break;
        case '_': closingMarkers += '_'; break;
        case '~': closingMarkers += '~'; break;
        case '[': closingMarkers += ']'; break;
        case '{': closingMarkers += '}'; break;
      }
    }

    return openingMarkers + firstChar + closingMarkers;
  }

  /// Marks the word at the specified index in the `marked` list.
  ///
  /// This method iterates through the `marked` list and sets the value to `true`
  /// at the specified index, indicating that the word at that position is marked.
  ///
  /// \param index The index of the word to mark.
  /// \param marked A list of lists of booleans representing the marked words.
  void mark(int index, List<List<bool>> marked) {
    var current = 0;
    for (var i = 0; i < marked.length; i++) {
      for (var j = 0; j < marked[i].length; j++) {
        if (marked[i][j]) continue; // not counting 'true'
        if (current == index) {
          marked[i][j] = true;
          return;
        }
        current += 1;
      }
    }
  }

  RegExp get wordDelimiter {
    return languageCode == 'zh' ? wordDelimiterZh : wordDelimiterEn;
  }

  RegExp get referenceDelimiter {
    if (languageCode == 'zh') return referenceDelimiterZh;
    if (languageCode == 'he' || languageCode == 'ar') return referenceDelimiterRtl;
    return referenceDelimiterEn;
  }

  // Reference delimiter for RTL scripts (Hebrew/Arabic):
  // Split on whitespace boundaries between letter sequences,
  // treating geresh/gershayim as part of the preceding token.
  @visibleForTesting
  static final referenceDelimiterRtl = RegExp(
      r'(?<=[\p{L}\d׳״]\s+)(?=\S)',
      unicode: true);

  @visibleForTesting
  String get languageCode {
    return I<CurrentAccount>().language.languageCode;
  }

  /// Returns the chapter:verse separator for the user's reference language.
  /// German/Danish use comma, French uses period, others use colon.
  String get chapterVerseSeparator {
    final langCode = I<CurrentAccount>().langRef.languageCode;
    if (_commaLanguages.contains(langCode)) return ',';
    if (_periodLanguages.contains(langCode)) return '.';
    return ':';
  }

  /// Generates a list of new words from the difference between the previous and next text.
  List<String> newText(String prev, String next) {
    return splitText(next.substring(differingPos(prev, next)))
        .map((word) => stripPunctuation(word))
        .toList();
  }

  int differingPos(String a, String b) {
    int i = 0;
    while (a.length > i && b.length > i && a[i] == b[i]) {
      i++;
    }
    return i;
  }

  /// Wraps the differences between the original and extended strings in square brackets.
  ///
  /// The additional parts (without surrounding spaces) in the extended string are wrapped in square brackets.
  ///
  /// Example en:
  /// original = 'abc 11 def 12 ghi',
  /// extended = '1 abc 11 def 12 12 ghi 11'
  /// Result: '[1] abc 11 def [12] 12 ghi [11]'
  ///
  /// Example zh:
  /// original = '这是一个测试。这是另一行。',
  /// extended = '15这是一个测试。6 这是另一行。'
  /// Result: '[15]这是一个测试。[6] 这是另一行。'
  String wrapDifferences(String original, String extended) {
    final originalChars = original.split('');
    final extendedChars = extended.split('');

    final wrappedChars = <String>[];
    var i = 0;
    var j = 0;
    var inBracket = false;
    var bracketContent = <String>[];
    var leadingSpace = '';
    var trailingSpace = '';

    while (j < extendedChars.length) {
      if (i < originalChars.length && originalChars[i] == extendedChars[j]) {
        if (inBracket) {
          wrappedChars.add(leadingSpace);
          wrappedChars.add('[${bracketContent.join('').trim()}]');
          wrappedChars.add(trailingSpace);
          bracketContent = [];
          inBracket = false;
          leadingSpace = '';
          trailingSpace = '';
        }
        wrappedChars.add(extendedChars[j]);
        i++;
        j++;
      } else {
        if (!inBracket) {
          inBracket = true;
          if (extendedChars[j].trim().isEmpty) {
            leadingSpace = extendedChars[j];
          } else {
            bracketContent.add(extendedChars[j]);
          }
        } else if (bracketContent.isNotEmpty &&
            extendedChars[j].trim().isEmpty) {
          trailingSpace = extendedChars[j];
        } else {
          bracketContent.add(extendedChars[j]);
        }
        j++;
      }
    }

    if (inBracket) {
      wrappedChars.add(leadingSpace);
      wrappedChars.add('[${bracketContent.join('').trim()}]');
      wrappedChars.add(trailingSpace);
    }

    return wrappedChars.join('').replaceAll('[]', ''); // remove empty brackets
  }

  /// ANR Prevention: Async version for large texts that yields control periodically
  Future<String> wrapDifferencesAsync(String original, String extended) async {
    final originalChars = original.split('');
    final extendedChars = extended.split('');

    final wrappedChars = <String>[];
    var i = 0;
    var j = 0;
    var inBracket = false;
    var bracketContent = <String>[];
    var leadingSpace = '';
    var trailingSpace = '';
    var processedCount = 0;

    while (j < extendedChars.length) {
      // ANR Prevention: Yield control every 100 characters for large texts
      if (processedCount % 100 == 0 && processedCount > 0) {
        await Future.delayed(Duration.zero);
      }
      
      if (i < originalChars.length && originalChars[i] == extendedChars[j]) {
        if (inBracket) {
          wrappedChars.add(leadingSpace);
          wrappedChars.add('[${bracketContent.join('').trim()}]');
          wrappedChars.add(trailingSpace);
          bracketContent = [];
          inBracket = false;
          leadingSpace = '';
          trailingSpace = '';
        }
        wrappedChars.add(extendedChars[j]);
        i++;
        j++;
      } else {
        if (!inBracket) {
          inBracket = true;
          if (extendedChars[j].trim().isEmpty) {
            leadingSpace = extendedChars[j];
          } else {
            bracketContent.add(extendedChars[j]);
          }
        } else if (bracketContent.isNotEmpty &&
            extendedChars[j].trim().isEmpty) {
          trailingSpace = extendedChars[j];
        } else {
          bracketContent.add(extendedChars[j]);
        }
        j++;
      }
      processedCount++;
    }

    if (inBracket) {
      wrappedChars.add(leadingSpace);
      wrappedChars.add('[${bracketContent.join('').trim()}]');
      wrappedChars.add(trailingSpace);
    }

    return wrappedChars.join('').replaceAll('[]', ''); // remove empty brackets
  }

  /// Formats verse numbers in the given text for proper display in Typogram.
  ///
  /// This method replaces spaces after verse numbers (in square brackets) with a
  /// non-breaking space character (\u00A0) to ensure proper formatting and spacing.
  ///
  /// Example:
  /// ```dart
  /// patchVerseNumber("[1] In the beginning [2] was the Word");
  /// // Returns: "[1]\u00A0In the beginning [2]\u00A0was the Word"
  /// ```
  String patchVerseNumber(String text) {
    return text.replaceAllMapped(
      RegExp(r'(?<=\[\S+\]) ?'),
      (Match match) {
        if (match.group(0) == ' ') {
          return '\u00A0';
        } else {
          return '';
        }
      },
    );
  }

  /// Strips verse numbers from the given text.
  ///
  /// This method removes any verse numbers enclosed in square brackets
  /// and any optional space following them.
  ///
  /// Example:
  /// ```dart
  /// stripVerseNumbers("[1] In the beginning [2] was the Word");
  /// // Returns: "In the beginning was the Word"
  /// ```
  String stripVerseNumbers(String text) {
    return text.replaceAll(RegExp(r'\[\S+\]\s?'), '');
  }

  /// Converts verse numbers in the given text to a spoken format.
  ///
  /// This method replaces any space following verse numbers enclosed in square brackets
  /// with an ellipsis character.
  ///
  /// Example:
  /// ```dart
  /// spokenVerseNumbers("[1] In the beginning [2] was the Word");
  /// // Returns: "[1]… In the beginning [2]… was the Word"
  /// ```
  String spokenVerseNumbers(String text) {
    return text.replaceAll(RegExp(r'(?<=\[\S+\])\s?'), ' — ');
  }
}
