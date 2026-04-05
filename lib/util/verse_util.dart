import 'dart:math';
import 'dart:ui';

import 'package:app_core/app_core.dart';
import 'package:repository/repository.dart';

import '../models/book.dart';
import '../models/verse.dart';
import 'numerals.dart';

// Record type definitions for isolate computations
typedef VersesParams = ({List<Verse> verses, VerseOrder order});
typedef VersesDatedParams = ({
  List<Verse> verses,
  VerseOrder order,
  LocalDate today
});

class FromEntitiesArgs {
  final Iterable<VerseEntity> entities;
  final Map<String, Book> books;
  final int reviewLimit;
  final double reviewFrequency;
  final int deviceId;

  FromEntitiesArgs(this.entities, this.books, this.reviewLimit,
      this.reviewFrequency, this.deviceId);
}



abstract class VerseUtil {
  static const String delimiter = r'[:.,。：、．・章]';
  static const String rangeDelimiter = r'[-〜～一—至]';
  
  // Character class for verse subdivisions (Latin, Chinese, Japanese, Korean)
  static const String subdivisionChars = r'[a-zA-Z上中下甲乙丙丁戊己庚辛壬癸ァ-ヶぁ-ゖ가-힣ㄱ-ㅎ]';
  
  static final _westernDigits = RegExp(r'\d+');
  static final _delimiterRegex = RegExp(delimiter);

  static const Set<String> singleChapterBooks = {
    'OBA',  // Obadiah
    'PHM',  // Philemon
    '2JN',  // 2 John
    '3JN',  // 3 John
    'JUD',  // Jude
  };


  static List<Verse> fromEntities(FromEntitiesArgs args) {
    return args.entities
        .map<Verse>((VerseEntity entity) => Verse.fromEntity(
              entity,
              due: due(
                  commit: entity.commit,
                  review: entity.review,
                  level: entity.level,
                  reviewLimit: args.reviewLimit,
                  reviewFrequency: args.reviewFrequency),
              color: color(entity.level),
              rank: rank(entity.reference, args.books),
              modifiedBy: args.deviceId,
            ))
        .toList();
  }


  static List<Verse> mapVersesToBoxAll(VersesParams params) {
    final result = params.verses.where((verse) => true).toList();
    result.sort(VerseUtil.compare(params.order));
    return result;
  }

  static List<Verse> mapVersesToBoxNew(VersesParams params) {
    final result = params.verses.where((verse) => verse.due == null).toList();
    result.sort(VerseUtil.compare(params.order));
    return result;
  }

  static List<Verse> mapVersesToBoxDue(VersesDatedParams params) {
    final result = params.verses
        .where((verse) => verse.due != null && params.today >= verse.due!)
        .toList();
    result.sort(VerseUtil.compare(params.order));
    return result;
  }

  static List<Verse> mapVersesToBoxKnown(VersesDatedParams params) {
    final result = params.verses
        .where((verse) => verse.due != null && verse.due! > params.today)
        .toList();
    result.sort(VerseUtil.compare(params.order));
    return result;
  }

  static Color color(int level) {
    // todo: get default color from account settings
    return level < 0
        ? AppColor.base
        : FlatDark.wheel[level % Flat.wheel.length];
  }

  static LocalDate? due({
    LocalDate? commit,
    LocalDate? review,
    int? level,
    required int reviewLimit,
    required double reviewFrequency,
  }) {
    if (review == null || level == null || level < 0) {
      return commit; // RETURN
    }
    final offset = dueOffset(level, reviewFrequency: reviewFrequency);
    return review +
        (reviewLimit == 0 || reviewLimit >= offset ? offset : reviewLimit);
  }

  static int dueOffset(int level, {required double reviewFrequency}) {
    return level < 1 ? 0 : min(pow(reviewFrequency, level - 1).truncate(), MAX_REVIEW_LIMIT);
  }

  static int rank(String reference, Map<String, Book> books,
      {String? langCode}) {
    final bk = book(reference, books);
    if (bk.index == 0) return 0;
    final lang = langCode ?? bk.languageCode;

    final ch = chapter(reference, books, langCode: lang);
    final vs = ch > 0 ? first(reference, books, langCode: lang) : 0;

    return bk.index * 1000000 + ch * 1000 + vs;
  }

  static Book book(String reference, Map<String, Book> books) {
    final refLower = reference.toLowerCase();
    
    // Simply use the pattern from each Book instance
    for (final entry in books.entries) {
      if (entry.value.pattern.hasMatch(refLower)) {
        return entry.value;
      }
    }
    
    return Book(null, 0, null, null, null);
  }


  static int chapter(String reference, Map<String, Book> books,
      {String? langCode}) {
    final bk = book(reference, books);

    // Check if this is a single-chapter book
    if (singleChapterBooks.contains(bk.key)) {
      return 1; // Single-chapter books always have chapter 1
    }

    // Strip the book name to avoid matching numbers in book names
    // (e.g., Korean "요한1서", German "1.Korinther", Dutch "2. Sam")
    final refAfterBook = _stripBookName(reference, bk);
    final lang = langCode ?? bk.languageCode;

    // Try locale-native numerals first, then fall back to Western digits
    final localeMatch = Numerals.digitRegExp(lang).firstMatch(refAfterBook);
    if (localeMatch != null) {
      return Numerals.toInt(localeMatch.group(0)!);
    }

    // Fallback: Western digits
    final match = _westernDigits.firstMatch(refAfterBook);
    return match == null ? 0 : int.parse(match.group(0)!);
  }

  /// Strips the book name from the reference, returning the remaining portion.
  /// Returns lowercase to avoid index issues with locale-dependent case transformations.
  static String _stripBookName(String reference, Book bk) {
    final refLower = reference.toLowerCase();
    final match = bk.pattern.firstMatch(refLower);
    return match != null ? refLower.substring(match.end) : refLower;
  }

  static int first(String reference, Map<String, Book> books,
      {String? langCode}) {
    final bk = book(reference, books);
    final lang = langCode ?? bk.languageCode;

    // Check if this is a single-chapter book
    if (singleChapterBooks.contains(bk.key)) {
      return _firstForSingleChapterBook(reference, lang);
    }

    // Normal parsing: find the verse number after "chapter<delimiter>"
    return _parseVerseAfterDelimiter(reference, lang);
  }

  /// Parses the verse number that follows a chapter+delimiter pattern.
  /// Uses capture groups instead of lookbehinds to support variable-length
  /// locale-native numerals (e.g., Hebrew gematria).
  static int _parseVerseAfterDelimiter(String reference, String? langCode) {
    final num = Numerals.digitPattern(langCode);
    // Match: number, delimiter, number — capture the verse (last number)
    final pattern = RegExp('(?:$num|\\d+)\\s*$delimiter\\s*($num)');
    final match = pattern.firstMatch(reference);
    if (match != null) return Numerals.toInt(match.group(1)!);

    // Fallback: Western digits with lookbehind
    final fallback = RegExp(r'(?<=\d+\s*' + delimiter + r'\s*)\d+');
    final fallbackMatch = fallback.firstMatch(reference);
    return fallbackMatch == null ? 0 : int.parse(fallbackMatch.group(0)!);
  }

  // Helper method to get verse number for single-chapter books
  static int _firstForSingleChapterBook(String reference, String? langCode) {
    final num = Numerals.digitPattern(langCode);
    // Pattern to match: BookName Number[subdivision][range] (not BookName Number:Number)
    final simplePattern = RegExp(
        '\\p{L}+\\s+($num|\\d+)(?:$subdivisionChars)?'
        '(?:\\s*$rangeDelimiter\\s*(?:$num|\\d+)$subdivisionChars?)?\\s*\$',
        unicode: true);
    final match = simplePattern.firstMatch(reference);

    if (match != null && !reference.contains(_delimiterRegex)) {
      // This is "BookName Number" format - the number is the verse
      return Numerals.toInt(match.group(1)!);
    } else {
      // This is "BookName Chapter:Verse" format - use normal parsing
      return _parseVerseAfterDelimiter(reference, langCode);
    }
  }

  static int Function(Verse, Verse) compare(VerseOrder order) {
    switch (order) {
      case VerseOrder.ALPHABET_ASC:
        return (a, b) => _or(a, b, order, VerseOrder.TOPIC_ASC, VerseOrder.DATE_ASC);
      case VerseOrder.ALPHABET_DESC:
        return (a, b) => _or(a, b, order, VerseOrder.TOPIC_DESC, VerseOrder.DATE_DESC);
      case VerseOrder.CANON_ASC:
        return (a, b) => _or(a, b, order, VerseOrder.ALPHABET_ASC, VerseOrder.DATE_ASC);
      case VerseOrder.CANON_DESC:
        return (a, b) => _or(a, b, order, VerseOrder.ALPHABET_DESC, VerseOrder.DATE_DESC);
      case VerseOrder.TOPIC_ASC:
        return (a, b) =>
            _or(a, b, order, VerseOrder.CANON_ASC, VerseOrder.ALPHABET_ASC);
      case VerseOrder.TOPIC_DESC:
        return (a, b) =>
            _or(a, b, order, VerseOrder.CANON_DESC, VerseOrder.ALPHABET_DESC);
      case VerseOrder.DATE_ASC:
        return (a, b) => _or(a, b, order, VerseOrder.LEVEL_ASC, VerseOrder.CANON_ASC,
            VerseOrder.ALPHABET_ASC);
      case VerseOrder.DATE_DESC:
        return (a, b) => _or(a, b, order, VerseOrder.LEVEL_DESC, VerseOrder.CANON_DESC,
            VerseOrder.ALPHABET_DESC);
      case VerseOrder.LEVEL_ASC:
        return (a, b) => _or(a, b, order, VerseOrder.DATE_ASC, VerseOrder.CANON_ASC,
            VerseOrder.ALPHABET_ASC);
      case VerseOrder.LEVEL_DESC:
        return (a, b) => _or(a, b, order, VerseOrder.DATE_DESC, VerseOrder.CANON_DESC,
            VerseOrder.ALPHABET_DESC);
      default:
        return _compare(order);
    }
  }

  static int Function(Verse, Verse) _compare(VerseOrder order) {
    switch (order) {
      case VerseOrder.ALPHABET_ASC:
        return (a, b) => TextUtil.compareDiacriticInsensitive(a.reference, b.reference);
      case VerseOrder.CANON_ASC:
        return (a, b) => (a.rank ?? 0).compareTo(b.rank ?? 0);
      case VerseOrder.TOPIC_ASC:
        return (a, b) => compareInitialNumbers(a.topic ?? '', b.topic ?? '');
      case VerseOrder.DATE_ASC:
        final zero = LocalDate(2001, 1, 1);
        return (a, b) => a.due == null && b.due == null
            ? a.id.compareTo(b.id)
            : (a.due ?? zero).compareTo(b.due ?? zero);
      case VerseOrder.LEVEL_ASC:
        return (a, b) => a.level.compareTo(b.level);
      case VerseOrder.RANDOM:
        return (a, b) => Random().nextInt(2) * 2 - 1;
      case VerseOrder.ID:
        return (a, b) => -a.id.compareTo(b.id);
      case VerseOrder.DATE_DESC:
        final far = LocalDate(9999, 12, 31);
        return (a, b) => a.due == null && b.due == null
            ? -a.id.compareTo(b.id)
            : (b.due ?? far).compareTo(a.due ?? far);
      case VerseOrder.ALPHABET_DESC:
        final cmp = _compare(VerseOrder.ALPHABET_ASC);
        return (a, b) => -cmp(a, b);
      case VerseOrder.CANON_DESC:
        final cmp = _compare(VerseOrder.CANON_ASC);
        return (a, b) => -cmp(a, b);
      case VerseOrder.TOPIC_DESC:
        final cmp = _compare(VerseOrder.TOPIC_ASC);
        return (a, b) => -cmp(a, b);
      case VerseOrder.LEVEL_DESC:
        final cmp = _compare(VerseOrder.LEVEL_ASC);
        return (a, b) => -cmp(a, b);
    }
  }

  static int _or(Verse a, Verse b, VerseOrder order1, VerseOrder order2,
      [VerseOrder? order3, VerseOrder? order4]) {
    final result1 = _compare(order1)(a, b);
    if (result1 != 0) return result1;
    final result2 = _compare(order2)(a, b);
    if (result2 != 0 || order3 == null) return result2;
    final result3 = _compare(order3)(a, b);
    if (result3 != 0 || order4 == null) return result3;
    return _compare(order4)(a, b);
  }

  /// Compares two strings. If both strings start with a number,
  /// and both numbers are different, the numbers are compared.
  /// Otherwise, the strings are compared alphabetically.
  static int compareInitialNumbers(String a, String b) {
    final pattern = RegExp(r'^\d+');
    final matchA = pattern.firstMatch(a);
    final matchB = pattern.firstMatch(b);

    if (matchA != null && matchB != null) {
      final numberA = int.parse(matchA.group(0)!);
      final numberB = int.parse(matchB.group(0)!);
      if (numberA != numberB) {
        return numberA.compareTo(numberB); // RETURN
      }
      // fall through and compare alphabetically
    }
    return TextUtil.compareDiacriticInsensitive(a, b);
  }

  /// Efficiently processes verses for widget display by truncating passages 
  /// and stripping markup in a single operation for optimal performance.
  /// This method processes all verses in one pass, avoiding multiple iterations.
  static List<Map<String, dynamic>> prepareVersesForWidget(
      List<Map<String, dynamic>> versesJson, {int maxPassageLength = 500}) {
    return versesJson.map((verseJson) => _prepareVerseForWidget(verseJson, maxPassageLength)).toList();
  }

  /// Efficiently processes a single verse by truncating then stripping markup.
  /// Order matters: truncate first to avoid processing unnecessary text.
  static Map<String, dynamic> _prepareVerseForWidget(
      Map<String, dynamic> verseJson, int maxPassageLength) {
    if (verseJson.containsKey('passage') && verseJson['passage'] is String) {
      String passage = verseJson['passage'] as String;
      
      // First truncate to avoid processing unnecessary text
      if (passage.length > maxPassageLength) {
        passage = '${passage.substring(0, maxPassageLength)}...';
      }
      
      // Then strip markup from the truncated text
      verseJson['passage'] = TextUtil.stripMarkup(passage);
    }
    return verseJson;
  }

  static bool hasRange(String reference, Map<String, Book> books,
      {String? langCode}) {
    final bk = book(reference, books);
    final lang = langCode ?? bk.languageCode;
    final num = Numerals.digitPattern(lang);
    // Multi-chapter: chapter:verse[subdivision]-[verse[subdivision]]
    if (reference.contains(RegExp(
        '(?:$num|\\d+)\\s*$delimiter\\s*(?:$num|\\d+)?$subdivisionChars?\\s*'
        '$rangeDelimiter(?:\\s*(?:$num|\\d+)$subdivisionChars?)?(?:\\s*)\$'))) {
      return true;
    }

    // Only if that fails, check for single-chapter book ranges (strict)
    return _hasSingleChapterBookRange(reference, bk, lang);
  }

  static int last(String reference, Map<String, Book> books,
      {String? langCode}) {
    final bk = book(reference, books);
    final lang = langCode ?? bk.languageCode;
    final num = Numerals.digitPattern(lang);

    // Multi-chapter: extract last verse from "chapter:verse-LAST"
    // Use capture group: number, delimiter, number?, rangeDelimiter, (number)
    final pattern = RegExp(
        '(?:$num|\\d+)\\s*$delimiter\\s*(?:$num|\\d+)?\\s*'
        '$rangeDelimiter\\s*($num|\\d+)(?=$subdivisionChars*\\s*\$)');
    final match = pattern.firstMatch(reference);
    if (match != null) {
      return Numerals.toInt(match.group(1)!);
    }

    // Only if that fails, try single-chapter book pattern (strict)
    return _lastFromSingleChapterRange(reference, bk, lang);
  }

  /// Checks if reference is a single-chapter book range (strict detection)
  static bool _hasSingleChapterBookRange(
      String reference, Book bk, String? langCode) {
    if (!singleChapterBooks.contains(bk.key)) {
      return false;
    }

    final num = Numerals.digitPattern(langCode);
    final pattern = RegExp('(?:$num|\\d+)$subdivisionChars?\\s*'
        '$rangeDelimiter\\s*(?:$num|\\d+)$subdivisionChars?');
    return pattern.hasMatch(reference) &&
        !reference.contains(_delimiterRegex);
  }

  /// Extracts the last verse number from single-chapter book ranges
  static int _lastFromSingleChapterRange(
      String reference, Book bk, String? langCode) {
    if (!singleChapterBooks.contains(bk.key)) {
      return 0;
    }

    final num = Numerals.digitPattern(langCode);
    // Capture the number after the range delimiter
    final pattern = RegExp(
        '(?:$num|\\d+)$subdivisionChars?\\s*$rangeDelimiter\\s*($num|\\d+)');
    final match = pattern.firstMatch(reference);
    return match == null ? 0 : Numerals.toInt(match.group(1)!);
  }
}
