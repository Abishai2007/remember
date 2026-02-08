import 'dart:math' show min;

import 'package:app_core/app_core.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';
import 'package:repository/repository.dart';

/// Result of a streak calculation: last active date, streak length,
/// and remaining talents.
typedef StreakResult = ({LocalDate date, int value, int talents});

typedef _DateContext = ({
  Set<String> activeDates,
  LocalDate? daysAnchor,
  int mergedTotalDays,
  LocalDate lastDate,
  LocalDate effectiveLimit,
});

typedef _ScanResult = ({
  List<int> segments,
  List<int> gaps,
  int? mergedDays,
  int mergedGap,
});

typedef _ValidatedStreak = ({int streakDays, int activeCount, int restCount});

class HasReachedGoalArgs {
  final List<ScoreEntity> scores;
  final LocalDate day;
  final int goal;

  HasReachedGoalArgs(this.scores, this.day, this.goal);
}

class DayScore extends Equatable {
  final LocalDate date;
  final int change;

  const DayScore(this.date, this.change);

  DayScore operator +(int value) {
    return DayScore(date, change + value);
  }

  @override
  List<Object?> get props => [date, change];

  @override
  String toString() {
    return 'DayScore { date: $date, change: $change }';
  }
}

class WeekScore extends Equatable {
  final LocalDate startDate;
  final int change;

  const WeekScore(this.startDate, this.change);

  WeekScore operator +(int value) {
    return WeekScore(startDate, change + value);
  }

  @override
  List<Object?> get props => [startDate, change];

  @override
  String toString() {
    return 'WeekScore { startDate: $startDate, change: $change }';
  }
}

// Utility class for score calculations and manipulations
// Do not create entities in its methods as they are used in isolates
abstract class ScoreUtil {
  static int dayScore(List<ScoreEntity> scores, LocalDate day) {
    return scores
        .where((score) => score.date == day)
        .fold<int>(0, (acc, score) => acc + score.change);
  }

  static bool hasReachedGoal(HasReachedGoalArgs args) {
    return args.goal > 0 && dayScore(args.scores, args.day) >= args.goal;
  }

  static List<DayScore> highScores(Iterable<ScoreEntity> scores) {
    var result = sortByHighest(scoreDays(scores).values.toList());
    if (result.length > 7) result = result.sublist(0, 7);
    return result;
  }

  static Map<String, DayScore> scoreDays(Iterable<ScoreEntity> scores) {
    final result = <String, DayScore>{};
    for (var score in scores) {
      if (score.vkey == 'days') continue;
      final key = score.date.formatIso();
      if (result[key] == null) {
        result[key] = DayScore(score.date, score.change);
      } else {
        result[key] = result[key]! + score.change;
      }
    }
    return result;
  }

  static Map<String, WeekScore> scoreWeeks(Iterable<ScoreEntity> scores) {
    final dayScores = scoreDays(scores);
    final result = <String, WeekScore>{};

    for (var entry in dayScores.entries) {
      final dayScore = entry.value;
      // Calculate the start of the week (Sunday) for this date
      final startOfWeek = dayScore.date.startOfWeek();
      final key = startOfWeek.formatIso();

      if (result[key] == null) {
        result[key] = WeekScore(startOfWeek, dayScore.change);
      } else {
        result[key] = result[key]! + dayScore.change;
      }
    }

    return result;
  }

  static List<DayScore> sortByHighest(List<DayScore> entries) {
    return entries.sorted((a, b) => -a.change.compareTo(b.change)).toList();
  }

  /// Keys of scores that are older than 4 months and not part of a highscore day.
  /// Keeps more unused scores than the replication server (63 days)
  /// because the user might change the device's date
  static List<String> obsoleteScoreKeys(
      ({LocalDate today, Iterable<ScoreEntity> allScores}) args) {
    final result = <String>[];
    final highScoreDates =
        ScoreUtil.highScores(args.allScores).map((dayScore) => dayScore.date);
    final dateLimit = args.today - 120;
    for (final score in args.allScores) {
      if (score.date <= dateLimit && !highScoreDates.contains(score.date)) {
        result.add(score.id.toString());
      }
    }
    return result;
  }

  /// One talent earned per this many active days.
  static const _talentDivisor = 6;

  /// Upper bound on total talents regardless of active-day count.
  static const _talentCap = 7;

  /// Backward scan stops after this many consecutive rest days.
  /// Equal to [_talentCap] because a longer gap is unbridgeable.
  static const _maxConsecutiveRest = _talentCap;

  /// Hard cutoff on today.diff(lastDate): larger values can never be bridged.
  /// Equal to [_talentCap] + 1 because trailing gap = diff − 1.
  static const _maxGapToToday = _talentCap + 1;

  /// Talents earned from [activeCount] active days.
  static int _talentBudget(int activeCount) =>
      min(activeCount ~/ _talentDivisor, _talentCap);

  static StreakResult? getStreak(
      ({List<ScoreEntity> scores, LocalDate today}) args) {
    final ctx = _buildDateContext(
        args.scores.where((s) => !s.deleted).toList(), args.today);
    if (ctx == null) return null;

    final scan = _scanSegments(
        lastDate: ctx.lastDate,
        effectiveLimit: ctx.effectiveLimit,
        activeDates: ctx.activeDates,
        daysAnchor: ctx.daysAnchor,
        mergedTotalDays: ctx.mergedTotalDays);

    final validated = _greedyValidate(
        segments: scan.segments,
        gaps: scan.gaps,
        mergedDays: scan.mergedDays,
        mergedGap: scan.mergedGap);
    if (validated == null) return null;

    return _checkTrailingGap(
        lastDate: ctx.lastDate,
        today: args.today,
        streakDays: validated.streakDays,
        activeCount: validated.activeCount,
        restCount: validated.restCount);
  }

  /// Phase 0: Build active-date set, extract anchor info, find date bounds.
  /// Returns `null` for empty scores, missing lastDate, or unbridgeable gap.
  static _DateContext? _buildDateContext(
      List<ScoreEntity> scores, LocalDate today) {
    if (scores.isEmpty) return null;

    final activeDates = <String>{};
    LocalDate? daysAnchor;
    int mergedTotalDays = 0;

    for (final score in scores) {
      if (score.vkey == 'days') {
        daysAnchor = score.date;
        mergedTotalDays = score.change;
      } else {
        activeDates.add(score.date.formatIso());
      }
    }

    // Find last and first active dates
    LocalDate? lastDate;
    LocalDate? firstDate;
    for (int i = scores.length - 1; i >= 0; i--) {
      if (scores[i].vkey != 'days') {
        lastDate ??= scores[i].date;
        firstDate = scores[i].date;
      }
    }
    lastDate ??= daysAnchor;
    if (lastDate == null) return null;

    // Early exit: gap to today can never be bridged
    if (today.diff(lastDate) > _maxGapToToday) return null;

    // Scan lower bound: earliest active date, or days anchor if earlier
    final scanLimit = firstDate ?? daysAnchor ?? lastDate;
    final effectiveLimit = daysAnchor != null && daysAnchor < scanLimit
        ? daysAnchor
        : scanLimit;

    return (
      activeDates: activeDates,
      daysAnchor: daysAnchor,
      mergedTotalDays: mergedTotalDays,
      lastDate: lastDate,
      effectiveLimit: effectiveLimit,
    );
  }

  /// Phase 1: Scan backward from [lastDate], collecting segment and gap
  /// run-lengths (most recent first). Stops at [_maxConsecutiveRest]
  /// consecutive rest days or [effectiveLimit].
  static _ScanResult _scanSegments({
    required LocalDate lastDate,
    required LocalDate effectiveLimit,
    required Set<String> activeDates,
    required LocalDate? daysAnchor,
    required int mergedTotalDays,
  }) {
    final segments = <int>[];
    final gaps = <int>[];
    int? mergedDays;
    int mergedGap = 0;
    int segCount = 0, gapCount = 0;
    bool inGap = false;
    int consecutiveRest = 0;

    for (LocalDate d = lastDate; ; d = d - 1) {
      final iso = d.formatIso();

      if (activeDates.contains(iso)) {
        if (inGap) {
          gaps.add(gapCount);
          gapCount = 0;
          inGap = false;
        }
        segCount++;
        consecutiveRest = 0;
      } else if (daysAnchor != null && d <= daysAnchor) {
        if (segCount > 0) segments.add(segCount);
        mergedGap = inGap ? gapCount : 0;
        mergedDays = mergedTotalDays;
        segCount = 0;
        break;
      } else {
        if (!inGap) {
          if (segCount > 0) segments.add(segCount);
          segCount = 0;
          inGap = true;
        }
        gapCount++;
        consecutiveRest++;
        if (consecutiveRest > _maxConsecutiveRest) break;
      }

      if (d <= effectiveLimit) break;
    }
    if (segCount > 0) segments.add(segCount);

    return (
      segments: segments,
      gaps: gaps,
      mergedDays: mergedDays,
      mergedGap: mergedGap,
    );
  }

  /// Phase 2: Greedy segment inclusion. Starting with the most recent segment,
  /// include each older gap+segment pair while the talent budget allows.
  /// Returns `null` if no segments and no anchor, or streakDays == 0.
  static _ValidatedStreak? _greedyValidate({
    required List<int> segments,
    required List<int> gaps,
    required int? mergedDays,
    required int mergedGap,
  }) {
    if (segments.isEmpty && mergedDays == null) return null;

    int activeCount = segments.isNotEmpty ? segments[0] : 0;
    int restCount = 0;
    int includedSegments = segments.isNotEmpty ? 1 : 0;

    for (int i = 0; i < gaps.length && i + 1 < segments.length; i++) {
      final newActive = activeCount + segments[i + 1];
      final newRest = restCount + gaps[i];
      if (newRest > _talentBudget(newActive)) break;
      activeCount = newActive;
      restCount = newRest;
      includedSegments++;
    }

    // Try including anchor (adds to value, NOT to talent budget).
    // Only reachable if all scanned segments were included in the greedy
    // expansion (the anchor sits right after the last segment).
    int streakDays = activeCount;
    if (mergedDays != null && includedSegments == segments.length) {
      final newRest = restCount + mergedGap;
      if (newRest <= _talentBudget(activeCount)) {
        restCount = newRest;
        streakDays += mergedDays;
      }
    }

    if (streakDays == 0) return null;

    return (
      streakDays: streakDays,
      activeCount: activeCount,
      restCount: restCount,
    );
  }

  /// Phase 3: Check trailing gap (lastDate to today). Returns the final
  /// streak record or `null` if the gap exceeds remaining talents.
  static StreakResult? _checkTrailingGap({
    required LocalDate lastDate,
    required LocalDate today,
    required int streakDays,
    required int activeCount,
    required int restCount,
  }) {
    final totalTalents = _talentBudget(activeCount);
    var remaining = totalTalents - restCount;
    final gapToToday = today.diff(lastDate) - 1;
    if (gapToToday > 0) {
      if (gapToToday > remaining) return null;
      remaining -= gapToToday;
    }

    return (
      date: lastDate,
      value: streakDays,
      talents: remaining,
    );
  }
}
