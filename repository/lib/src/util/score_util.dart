import 'dart:math' show min;

import 'package:app_core/app_core.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';
import 'package:repository/repository.dart';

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

  static ({LocalDate date, int value, int talents})? getStreak(
      ({List<ScoreEntity> scores, LocalDate today}) args) {
    final scores = args.scores.where((score) => !score.deleted).toList();
    if (scores.isEmpty) return null; // RETURN

    // 1. Build activeDates set and extract 'days' info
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
    if (lastDate == null) return null; // RETURN

    // Early exit: 8+ gap days to today can never be bridged (max 7 talents)
    if (args.today.diff(lastDate) > 8) return null; // RETURN

    // Scan lower bound: earliest active date, or days anchor if earlier
    final scanLimit = firstDate ?? daysAnchor ?? lastDate;
    final effectiveLimit = daysAnchor != null && daysAnchor < scanLimit
        ? daysAnchor
        : scanLimit;

    // 2. Phase 1: Scan backward, collect segments and gaps (most recent first).
    //    A segment is a run of consecutive active days.
    //    A gap is a run of consecutive rest days between segments.
    //    Stop at consecutiveRest > 7 or scan limit.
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
        if (consecutiveRest > 7) break;
      }

      if (d <= effectiveLimit) break;
    }
    if (segCount > 0) segments.add(segCount);

    // Phase 2: Greedy validation from most recent segment.
    //   Starting with the most recent segment, try including each older
    //   gap+segment pair. A gap is included only if the total active days
    //   (from all included segments) provide enough talents.
    if (segments.isEmpty && mergedDays == null) return null; // RETURN

    int activeCount = segments.isNotEmpty ? segments[0] : 0;
    int restCount = 0;
    int includedSegments = segments.isNotEmpty ? 1 : 0;

    for (int i = 0; i < gaps.length && i + 1 < segments.length; i++) {
      final newActive = activeCount + segments[i + 1];
      final newRest = restCount + gaps[i];
      if (newRest > min(newActive ~/ 6, 7)) break;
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
      if (newRest <= min(activeCount ~/ 6, 7)) {
        restCount = newRest;
        streakDays += mergedDays;
      }
    }

    if (streakDays == 0) return null; // RETURN

    // 3. Check trailing gap (lastDate to today)
    final totalTalents = min(activeCount ~/ 6, 7);
    var remaining = totalTalents - restCount;
    final gapToToday = args.today.diff(lastDate) - 1;
    if (gapToToday > 0) {
      if (gapToToday > remaining) return null; // RETURN
      remaining -= gapToToday;
    }

    return (
      date: lastDate,
      value: streakDays,
      talents: remaining,
    );
  }
}
