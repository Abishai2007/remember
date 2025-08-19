import 'dart:math';
import 'dart:ui';

import 'package:app_core/app_core.dart';
import 'package:collection/collection.dart' show IterableExtension;
import 'package:repository/repository.dart';

import '../models/book.dart';
import '../models/verse.dart';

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

class FromEntitiesArgsOptimized {
  final Iterable<VerseEntity> entities;
  final Map<String, Book> books;
  final Map<String, RegExp> precompiledPatterns;
  final int reviewLimit;
  final double reviewFrequency;
  final int deviceId;

  FromEntitiesArgsOptimized(this.entities, this.books, this.precompiledPatterns,
      this.reviewLimit, this.reviewFrequency, this.deviceId);
}

/// Cache for pre-compiled book regex patterns to eliminate repeated compilation
/// during verse ranking operations. Patterns are cached by language reference.
/// 
/// The cache maintains patterns for all languages encountered during the app's
/// lifetime. This approach is optimal because:
/// - Pattern compilation is expensive (regex parsing)
/// - Memory footprint is minimal (only regex objects)
/// - Users who switch languages benefit from instant pattern availability
/// - No need to recompile patterns when switching between accounts
class _BookPatternCache {
  static final Map<String, Map<String, RegExp>> _cache = {};
  
  /// Get pre-compiled regex patterns for the given language and books
  /// Creates and caches patterns if not already present for the language
  static Map<String, RegExp> getPatterns(String langRef, Map<String, Book> books) {
    if (!_cache.containsKey(langRef)) {
      _cache[langRef] = _compilePatterns(books);
    }
    return _cache[langRef]!;
  }
  
  /// Pre-compile all book patterns for faster verse ranking
  static Map<String, RegExp> _compilePatterns(Map<String, Book> books) {
    final patterns = <String, RegExp>{};
    for (final entry in books.entries) {
      final key = entry.key.toLowerCase();
      final name = entry.value.name?.toLowerCase() ?? '';
      patterns[entry.key] = RegExp(r'(' +
          key +
          r'\.?|' +
          name +
          r')\s*(?=\d+\s*(' +
          VerseUtil.delimiter +
          r'|$))');
    }
    return patterns;
  }
  
  /// Clear all cached patterns
  /// Note: Generally not needed as the cache efficiently handles multiple languages
  /// Only call if memory constraints require cache cleanup
  static void clearCache() => _cache.clear();
}

abstract class VerseUtil {
  static const String delimiter = r'[:.,。：、．]';

  /// Get precompiled patterns for the given language and books
  /// Public API for VerseService to access cached patterns
  static Map<String, RegExp> getPrecompiledPatterns(String langRef, Map<String, Book> books) {
    return _BookPatternCache.getPatterns(langRef, books);
  }

  /// Clear all cached regex patterns
  /// Note: Generally not needed as the cache efficiently handles multiple languages
  /// Only call if memory constraints require cache cleanup
  static void clearPatternCache() {
    _BookPatternCache.clearCache();
  }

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

  static List<Verse> fromEntitiesOptimized(FromEntitiesArgsOptimized args) {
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
              rank: rank(entity.reference, args.books, precompiledPatterns: args.precompiledPatterns),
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
    return level < 1 ? 0 : min(pow(reviewFrequency, level - 1).truncate(), 999);
  }

  static int rank(String reference, Map<String, Book> books, 
      {Map<String, RegExp>? precompiledPatterns}) {
    final bk = book(reference, books, precompiledPatterns: precompiledPatterns).index;
    final ch = bk > 0 ? chapter(reference) : 0;
    final vs = bk > 0 && ch > 0 ? first(reference) : 0;
    return bk * 1000000 + ch * 1000 + vs;
  }

  static Book book(String reference, Map<String, Book> books, 
      {Map<String, RegExp>? precompiledPatterns}) {
    final refLower = reference.toLowerCase();
    
    // Use precompiled patterns if available for massive performance boost
    if (precompiledPatterns != null) {
      for (final entry in books.entries) {
        final pattern = precompiledPatterns[entry.key];
        if (pattern != null && pattern.hasMatch(refLower)) {
          return entry.value;
        }
      }
    } else {
      // Fallback to original implementation if patterns not available
      final book = books.entries
          .firstWhereOrNull(
              (entry) => refLower.startsWith(_bookPattern(entry)))
          ?.value;
      if (book != null) return book;
    }
    
    return Book(null, 0, null, null);
  }

  static RegExp _bookPattern(MapEntry<String, Book> entry) {
    return RegExp(r'(' +
        entry.key.toLowerCase() +
        r'\.?|' +
        entry.value.name!.toLowerCase() +
        r')\s*(?=\d+\s*(' +
        delimiter +
        r'|$))');
  }

  static int chapter(String reference) {
    final pattern = RegExp(r'(?<=\D+)\d+');
    // does not work in Safari (https://stackoverflow.com/questions/51568821/works-in-chrome-but-breaks-in-safari-invalid-regular-expression-invalid-group)
    final match = pattern.firstMatch(reference);
    return match == null ? 0 : int.parse(match.group(0)!);
  }

  static int first(String reference) {
    final pattern = RegExp(r'(?<=\d+\s*' + delimiter + r'\s*)\d+');
    final match = pattern.firstMatch(reference);
    return match == null ? 0 : int.parse(match.group(0)!);
  }

  static int Function(Verse, Verse) compare(VerseOrder order) {
    // move to service
    switch (order) {
      case VerseOrder.ALPHABET:
        return (a, b) => _or(a, b, order, VerseOrder.TOPIC, VerseOrder.DATE);
      case VerseOrder.CANON:
        return (a, b) => _or(a, b, order, VerseOrder.ALPHABET, VerseOrder.DATE);
      case VerseOrder.TOPIC:
        return (a, b) =>
            _or(a, b, order, VerseOrder.CANON, VerseOrder.ALPHABET);
      case VerseOrder.DATE:
        return (a, b) => _or(a, b, order, VerseOrder.LEVEL, VerseOrder.CANON,
            VerseOrder.ALPHABET);
      case VerseOrder.LEVEL:
        return (a, b) => _or(a, b, order, VerseOrder.DATE, VerseOrder.CANON,
            VerseOrder.ALPHABET);
      default:
        return _compare(order);
    }
  }

  static int Function(Verse, Verse) _compare(VerseOrder order) {
    switch (order) {
      case VerseOrder.ALPHABET:
        return (a, b) => a.reference.compareTo(b.reference);
      case VerseOrder.CANON:
        return (a, b) => (a.rank ?? 0).compareTo(b.rank ?? 0);
      case VerseOrder.TOPIC:
        return (a, b) => compareInitialNumbers(a.topic ?? '', b.topic ?? '');
      case VerseOrder.DATE:
        final zero = LocalDate(2001, 1, 1);
        return (a, b) => a.due == null && b.due == null
            ? -a.id.compareTo(b.id)
            : (a.due ?? zero).compareTo(b.due ?? zero);
      case VerseOrder.LEVEL:
        return (a, b) => a.level.compareTo(b.level);
      case VerseOrder.RANDOM:
        return (a, b) => Random().nextInt(2) * 2 - 1;
      case VerseOrder.ID:
        return (a, b) => -a.id.compareTo(b.id);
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
    return a.compareTo(b);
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
}
