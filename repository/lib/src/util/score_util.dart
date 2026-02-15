import 'dart:math' show min;

import 'package:app_core/app_core.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';
import 'package:repository/repository.dart';

/// Result of a streak calculation: last active date, streak length,
/// remaining talents, and ISO date keys of rest days bridged by talents.
typedef StreakResult = ({LocalDate date, int value, int talents, Set<String> bridgedDates});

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
  static const vkeyDays = 'days';
  static const vkeyTotal = 'total';
  static const vkeyTalents = 'talents';

  /// Master set: ALL non-activity vkeys.
  /// When adding a new special vkey, add it here AND to at least one subset.
  /// A test enforces that anchorVkeys ∪ preservedOnMerge == specialVkeys.
  static const specialVkeys = {vkeyDays, vkeyTotal, vkeyTalents};

  /// Subset: skip in aggregation and active date detection.
  static const anchorVkeys = {vkeyDays, vkeyTalents};

  /// Subset: preserved during merge (not deleted with old individual scores).
  /// 'days' and 'talents' are NOT here — they are deleted and recreated.
  static const preservedOnMerge = {vkeyTotal};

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
      if (anchorVkeys.contains(score.vkey)) continue;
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

  /// One talent earned per this many consecutive active days.
  static const talentDivisor = 6;

  /// Upper bound on total talents regardless of active-day count.
  static const talentCap = 7;

  /// Backward scan stops after this many consecutive rest days.
  /// Equal to [talentCap] because a longer gap is unbridgeable.
  static const _maxConsecutiveRest = talentCap;

  /// Maximum days to scan backward when finding the earliest streak start.
  /// Must exceed the score retention period (120 days in [obsoleteScoreKeys])
  /// to ensure all retained scores are considered.
  static const _maxBackwardScan = 200;

  /// Hard cutoff on today.diff(lastDate): larger values can never be bridged.
  /// Equal to [talentCap] + 1 because trailing gap = diff − 1.
  static const _maxGapToToday = talentCap + 1;

  /// Consecutive talent model:
  /// 1. Build context: extract anchors, active dates, handle migration.
  /// 2. Walk forward: count consecutive active days, earn/spend talents.
  /// 3. Check trailing gap to today.
  static StreakResult? getStreak(
      ({List<ScoreEntity> scores, LocalDate today}) args) {
    final scores = args.scores.where((s) => !s.deleted).toList();
    if (scores.isEmpty) return null;

    // Extract special records and active dates
    LocalDate? daysAnchor;
    int mergedDays = 0;
    LocalDate? talentsDate;
    int talentsCount = -1; // -1 = no talents record (for migration)
    final activeDates = <LocalDate>{};

    for (final s in scores) {
      if (s.vkey == vkeyDays) {
        daysAnchor = s.date;
        mergedDays = s.change;
      } else if (s.vkey == vkeyTalents) {
        talentsDate = s.date;
        talentsCount = s.change;
      } else if (!anchorVkeys.contains(s.vkey)) {
        activeDates.add(s.date);
      }
    }

    // Find last active date (scores are sorted oldest-first)
    LocalDate? lastDate;
    for (int i = scores.length - 1; i >= 0; i--) {
      if (!anchorVkeys.contains(scores[i].vkey)) {
        lastDate = scores[i].date;
        break;
      }
    }
    lastDate ??= daysAnchor;
    if (lastDate == null) return null;

    // Early exit: gap to today can never be bridged
    if (args.today.diff(lastDate) > _maxGapToToday) return null;

    // Determine initial state and walk start
    int streakValue;
    int talents;
    int counter;
    LocalDate walkStart;

    if (daysAnchor != null && talentsCount >= 0) {
      // Have both 'days' and 'talents'
      streakValue = mergedDays;
      talents = talentsCount;
      counter = 0;
      walkStart = talentsDate! + 1;
    } else if (daysAnchor != null) {
      // Migration: 'days' without 'talents'
      streakValue = mergedDays;
      talents = min(mergedDays ~/ talentDivisor, talentCap);
      counter = mergedDays % talentDivisor;
      walkStart = daysAnchor + 1;
    } else {
      // No merged data — find earliest possible start
      streakValue = 0;
      talents = 0;
      counter = 0;
      walkStart = _findEarliestStart(lastDate, activeDates);
    }

    // Walk forward from walkStart to lastDate
    bool daysAnchorValid = daysAnchor != null;
    final bridgedDates = <String>{};
    for (LocalDate d = walkStart; d <= lastDate; d = d + 1) {
      final isNew = !daysAnchorValid || d > daysAnchor!;

      if (activeDates.contains(d)) {
        counter++;
        if (isNew) streakValue++;
        if (counter == talentDivisor) {
          talents = min(talents + 1, talentCap);
          counter = 0;
        }
      } else {
        // Rest day
        if (talents > 0) {
          talents--;
          counter = 0;
          bridgedDates.add(d.formatIso());
        } else {
          // Streak breaks — days anchor is no longer part of the streak
          streakValue = 0;
          talents = 0;
          counter = 0;
          daysAnchorValid = false;
          bridgedDates.clear();
        }
      }
    }

    if (streakValue == 0) return null;

    // Check trailing gap (lastDate to today)
    final gapToToday = args.today.diff(lastDate) - 1;
    if (gapToToday > 0) {
      if (gapToToday > talents) return null;
      for (int i = 1; i <= gapToToday; i++) {
        bridgedDates.add((lastDate + i).formatIso());
      }
      talents -= gapToToday;
    }

    return (date: lastDate, value: streakValue, talents: talents, bridgedDates: bridgedDates);
  }

  /// Scan backward from [lastDate] to find the earliest date that could be
  /// part of the streak. Stops at [_maxConsecutiveRest]+1 consecutive rest
  /// days (unbridgeable gap).
  static LocalDate _findEarliestStart(
      LocalDate lastDate, Set<LocalDate> activeDates) {
    LocalDate earliest = lastDate;
    int consecutiveRest = 0;
    for (LocalDate d = lastDate - 1; lastDate.diff(d) <= _maxBackwardScan; d = d - 1) {
      if (activeDates.contains(d)) {
        consecutiveRest = 0;
        earliest = d;
      } else {
        consecutiveRest++;
        if (consecutiveRest > _maxConsecutiveRest) break;
      }
    }
    return earliest;
  }
}
