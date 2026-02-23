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
  /// 'days' survives merge for historical milestone records.
  static const preservedOnMerge = {vkeyTotal, vkeyDays};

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
      if (score.date <= dateLimit &&
          !highScoreDates.contains(score.date) &&
          !anchorVkeys.contains(score.vkey)) {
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

  /// Decode a talents.change value into (talents, counter).
  /// Old format (change < 100): raw talent count, counter assumed 0.
  /// New format (change >= 100): talents = (change - 100) ~/ 10, counter = (change - 100) % 10.
  /// Base-100 encoding: digits map directly to values (e.g. 134 = talents 3, counter 4).
  static ({int talents, int counter}) decodeTalents(int change) {
    if (change < 100) return (talents: change, counter: 0);
    return (talents: (change - 100) ~/ 10, counter: (change - 100) % 10);
  }

  /// Encode talents and counter into a single int for talents.change.
  /// Uses base-100: 100 + talents * 10 + counter → range 100–175, never overlaps
  /// old format 0–99.
  static int encodeTalents(int talents, int counter) {
    assert(talents >= 0 && talents <= talentCap,
        'encodeTalents: talents must be 0–$talentCap (got $talents)');
    assert(counter >= 0 && counter < talentDivisor,
        'encodeTalents: counter must be 0–${talentDivisor - 1} (got $counter)');
    return 100 + talents * 10 + counter;
  }

  /// Consecutive talent model:
  /// 1. Build context: extract anchors, active dates, handle migration.
  /// 2. Walk forward: count consecutive active days, earn/spend talents.
  /// 3. Check trailing gap to today.
  static StreakResult? getStreak(
      ({List<ScoreEntity> scores, LocalDate today}) args) {
    final scores = args.scores.where((s) => !s.deleted).toList();
    if (scores.isEmpty) return null;

    // Extract active dates (vkeyTotal survives merge, so all active days present)
    final activeDates = <LocalDate>{};

    for (final s in scores) {
      if (!anchorVkeys.contains(s.vkey)) {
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
    if (lastDate == null) return null;

    // Early exit: gap to today can never be bridged
    if (args.today.diff(lastDate) > _maxGapToToday) return null;

    // Extract the most recent 'days' anchor for pruned-data recovery
    DayScore? daysAnchor;
    int? talentsAnchor;
    int talentsCounter = 0;
    LocalDate? talentsAnchorDate;
    for (final s in scores) {
      if (s.vkey == vkeyDays) {
        daysAnchor = DayScore(s.date, s.change);
      } else if (s.vkey == vkeyTalents) {
        final decoded = decodeTalents(s.change);
        talentsAnchor = decoded.talents;
        talentsCounter = decoded.counter;
        talentsAnchorDate = s.date;
      }
    }

    // Determine if the anchor connects to visible activity:
    // - Direct: activity exists at/before anchor date → true
    // - Talent-bridged: gap from anchor to first visible activity ≤ talent budget
    //   (needed when pruneDate is a rest day with gap to first visible activity)
    // - Stale (broken streak): neither condition met → false
    final useAnchor = daysAnchor != null &&
        daysAnchor.change > 0 &&
        (activeDates.any((d) => d <= daysAnchor!.date) ||
            _anchorBridgeable(daysAnchor!, talentsAnchor, activeDates));

    var walkStart = _findEarliestStart(lastDate, activeDates);

    // Initialize walk state, potentially seeded from anchor
    int streakValue = 0;
    int talents = 0;
    int counter = 0;

    if (useAnchor) {
      // days.change stores full streak; subtract only the visible dates
      // that the forward walk will actually count (from walkStart onward).
      // Using activeDates.length would over-count when old highscore dates
      // exist outside the streak (e.g. isolated dates months ago).
      // Exclude today: today's score wasn't part of the anchor calculation,
      // so counting it here would reduce prunedDays and create a ceiling.
      var visibleStreakDates =
          activeDates.where((d) => d >= walkStart && d < args.today).length;
      var prunedDays = daysAnchor!.change - visibleStreakDates;
      if (prunedDays > 0) {
        // Adjust walkStart to avoid double-counting talent earn/spend.
        // Both anchors are placed at pruneDate; walk only dates AFTER anchor.
        // - Direct (walkStart ≈ anchorDate): moves forward → no double-counting
        // - Gap (walkStart > anchorDate): moves backward → rest days bridged
        if (talentsAnchorDate != null) {
          walkStart = talentsAnchorDate + 1;
          // Recompute: fewer visible dates → larger prunedDays
          visibleStreakDates =
              activeDates.where((d) => d >= walkStart && d < args.today).length;
          prunedDays = daysAnchor.change - visibleStreakDates;
        }

        streakValue = prunedDays;
        if (talentsAnchor != null) {
          // Talent anchor stores actual talent count and earning counter
          // after bridging rest days in the pruned region.
          talents = talentsAnchor;
          counter = talentsCounter;
        } else if (prunedDays >= talentDivisor * talentCap) {
          talents = talentCap;
          counter = 0;
        } else {
          talents = prunedDays ~/ talentDivisor;
          counter = prunedDays % talentDivisor;
        }
      }
    }

    // Walk forward from walkStart to lastDate
    final bridgedDates = <String>{};
    for (LocalDate d = walkStart; d <= lastDate; d = d + 1) {
      if (activeDates.contains(d)) {
        streakValue++;
        counter++;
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
          // Streak breaks — reset counters but keep historical bridgedDates
          streakValue = 0;
          talents = 0;
          counter = 0;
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

  /// Whether the gap from the anchor date to the first visible activity
  /// can be bridged by the talent anchor's talent count.
  static bool _anchorBridgeable(
      DayScore anchor, int? talents, Set<LocalDate> activeDates) {
    if (talents == null || talents <= 0) return false;
    // Find earliest visible activity after the anchor
    LocalDate? firstAfter;
    for (final d in activeDates) {
      if (d > anchor.date && (firstAfter == null || d < firstAfter)) {
        firstAfter = d;
      }
    }
    if (firstAfter == null) return false;
    final gap = firstAfter.diff(anchor.date) - 1; // rest days between
    return gap <= talents;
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
