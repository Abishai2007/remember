import 'dart:math' show max, min;

import 'package:app_core/app_core.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';
import 'package:repository/repository.dart';

/// Result of a streak calculation: last active date, streak length,
/// remaining talents, and ISO date keys of rest days bridged by talents.
/// [anchorSnapshot] captures the walk state at pruneDate so mergeScores can
/// create a combined anchor without a separate talent walk.
typedef StreakResult = ({
  LocalDate date,
  int value,
  int talents,
  Set<String> bridgedDates,
  List<DayScore> brokenStreaks,
  ({int days, int talents, int counter})? anchorSnapshot,
});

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

  /// Historical streak milestones from preserved days anchors, sorted highest first.
  /// Capped at 7 (matching storage cap in mergeScores).
  static List<DayScore> streakMilestones(Iterable<ScoreEntity> scores,
      {LocalDate? today}) {
    final scoresList = scores.toList();
    final days = scoresList
        .where((s) => s.vkey == vkeyDays && !s.deleted)
        .map((s) => DayScore(s.date, s.change))
        .toList();
    if (today != null) {
      final activeDates = <LocalDate>{};
      for (final s in scoresList) {
        if (!s.deleted && !anchorVkeys.contains(s.vkey)) {
          activeDates.add(s.date);
        }
      }

      final streak = getStreak((scores: scoresList, today: today, pruneDate: null));
      if (streak != null) {
        final streakStart = today - streak.value - talentCap;
        days.removeWhere((d) => d.date >= streakStart);
        days.add(DayScore(today, streak.value));
        days.addAll(streak.brokenStreaks);

        // Find active dates before the coverage boundary to capture older
        // broken streaks that fall outside getStreak's backward walk window.
        // The coverage boundary is the earliest date already covered by
        // brokenStreaks or the current streak removal window.
        var coverageBoundary = streakStart;
        for (final bs in streak.brokenStreaks) {
          final bsStart = bs.date - bs.change + 1;
          if (bsStart < coverageBoundary) coverageBoundary = bsStart;
        }
        _addClusters(days, activeDates.where((d) => d < coverageBoundary));
      } else {
        // No current streak — scan ALL active dates for historical clusters
        _addClusters(days, activeDates);
      }
    }
    // Deduplicate by date, keeping the higher value
    final byDate = <LocalDate, DayScore>{};
    for (final d in days) {
      final existing = byDate[d.date];
      if (existing == null || d.change > existing.change) byDate[d.date] = d;
    }
    var result = sortByHighest(byDate.values.toList());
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
    return entries.sorted((a, b) {
      final cmp = -a.change.compareTo(b.change);
      return cmp != 0 ? cmp : -a.date.compareTo(b.date);
    }).toList();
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

  /// Reliable data window matching mergeScores pruneDate (today - 55).
  /// Beyond this, vkeyTotal scores are pruned, so streak reconstruction
  /// from raw data alone is unreliable.
  static const pruneWindow = 55;

  /// Hard cutoff on today.diff(lastDate): larger values can never be bridged.
  /// Equal to [talentCap] + 1 because trailing gap = diff − 1.
  static const _maxGapToToday = talentCap + 1;

  /// Decode a talents.change value into (days, talents, counter).
  /// Legacy format (change < 10): raw talent count (0–7), days and counter unknown.
  /// Combined format (change >= 10): days*100 + talents*10 + counter.
  /// Example: 12943 → 129 days, 4 talents, counter 3.
  static ({int days, int talents, int counter}) decodeTalents(int change) {
    if (change < 10) {
      return (days: 0, talents: min(change, talentCap), counter: 0);
    }
    return (
      days: change ~/ 100,
      talents: (change % 100) ~/ 10,
      counter: change % 10,
    );
  }

  /// Encode combined anchor: days*100 + talents*10 + counter.
  /// Minimum encoded value is 10 (0 days, 1 talent, counter 0); never overlaps legacy 0–9.
  static int encodeCombined(int days, int talents, int counter) {
    assert(days >= 0, 'encodeCombined: days must be >= 0 (got $days)');
    assert(talents >= 0 && talents <= talentCap,
        'encodeCombined: talents must be 0–$talentCap (got $talents)');
    assert(counter >= 0 && counter < talentDivisor,
        'encodeCombined: counter must be 0–${talentDivisor - 1} (got $counter)');
    return days * 100 + talents * 10 + counter;
  }

  /// Consecutive talent model:
  /// 1. Build context: extract anchors, active dates, handle migration.
  /// 2. Walk forward: count consecutive active days, earn/spend talents.
  /// 3. Check trailing gap to today.
  /// [pruneDate] enables anchor snapshot capture for mergeScores.
  static StreakResult? getStreak(
      ({List<ScoreEntity> scores, LocalDate today, LocalDate? pruneDate}) args) {
    final scores = args.scores.where((s) => !s.deleted).toList();
    if (scores.isEmpty) return null;

    // Extract active dates and last active date (scores sorted oldest-first)
    final activeDates = <LocalDate>{};
    LocalDate? lastDate;
    for (final s in scores) {
      if (!anchorVkeys.contains(s.vkey)) {
        activeDates.add(s.date);
        lastDate = s.date;
      }
    }
    if (lastDate == null) return null;

    // Early exit: gap to today can never be bridged
    if (args.pruneDate == null && args.today.diff(lastDate) > _maxGapToToday) return null;

    // Extract anchors (most recent of each type)
    DayScore? daysAnchor;
    int? talentsChange;
    LocalDate? talentsAnchorDate;
    for (final s in scores) {
      if (s.vkey == vkeyDays) {
        daysAnchor = DayScore(s.date, s.change);
      } else if (s.vkey == vkeyTalents) {
        talentsChange = s.change;
        talentsAnchorDate = s.date;
      }
    }

    var walkStart = lastDate; // default; overwritten below
    int streakValue = 0;
    int talents = 0;
    int counter = 0;

    if (talentsChange != null && talentsChange >= 10 && talentsAnchorDate != null) {
      // ── Combined anchor: seed directly, walk from anchor + 1 ──
      final decoded = decodeTalents(talentsChange);
      streakValue = decoded.days;
      talents = decoded.talents;
      counter = decoded.counter;
      walkStart = talentsAnchorDate + 1;
    } else if (daysAnchor != null && daysAnchor.change > 0) {
      // ── Legacy anchor: days ± optional legacy talents (<10) ──
      final connectDate = talentsAnchorDate ?? daysAnchor.date;
      final useAnchor =
          activeDates.any((d) => d <= connectDate) ||
          _anchorBridgeable(
              DayScore(connectDate, daysAnchor.change),
              talentsChange != null ? min(talentsChange, talentCap) : null,
              activeDates);

      // No prune cap needed: legacy anchor's daysAnchor.change provides the
      // authoritative streak length, so _findEarliestStart only determines
      // which visible dates fall within the walk window.
      walkStart = _findEarliestStart(lastDate, activeDates);

      if (useAnchor) {
        var visibleStreakDates =
            activeDates.where((d) => d >= walkStart && d < args.today).length;
        var prunedDays = daysAnchor.change - visibleStreakDates;
        if (prunedDays > 0) {
          if (talentsAnchorDate != null) {
            walkStart = talentsAnchorDate + 1;
            visibleStreakDates =
                activeDates.where((d) => d >= walkStart && d < args.today).length;
            prunedDays = daysAnchor.change - visibleStreakDates;
          }
          streakValue = prunedDays;
          if (talentsChange != null) {
            talents = min(talentsChange, talentCap);
            counter = 0;
          } else {
            final derived = _deriveTalents(prunedDays);
            talents = derived.talents;
            counter = derived.counter;
          }
        }
      }
    } else {
      // ── No anchor: walk from earliest visible activity ──
      // Beyond pruneWindow, gaps are unreliable (pruned data vs real rest),
      // so _findEarliestStart only follows consecutive activity past that bound.
      walkStart = _findEarliestStart(lastDate, activeDates,
          earliest: args.today - pruneWindow);
    }

    // Save seed for pre-walk snapshot (used when pruneDate < walkStart)
    final seedSnapshot = (days: streakValue, talents: talents, counter: counter);

    // Walk forward from walkStart to lastDate
    final bridgedDates = <String>{};
    final brokenStreaks = <DayScore>[];
    LocalDate lastActiveDate = walkStart;
    ({int days, int talents, int counter})? snapshot;
    bool brokeSincePrune = false;

    // Pre-walk snapshot if pruneDate is before walkStart.
    // seedSnapshot.days covers streak days before walkStart; subtract the
    // gap so the anchor at pruneDate encodes the state at that earlier date.
    if (args.pruneDate != null && args.pruneDate! < walkStart) {
      final gap = walkStart.diff(args.pruneDate!) - 1;
      final adjDays = max(0, seedSnapshot.days - gap);
      // Recompute talents/counter from adjDays (not from seedSnapshot) because
      // at pruneDate the legacy talents anchor doesn't exist yet — it's at
      // talentsAnchorDate which is after pruneDate. The best approximation is
      // to derive from the adjusted day count assuming consecutive activity.
      final derived = _deriveTalents(adjDays);
      snapshot = (days: adjDays, talents: derived.talents, counter: derived.counter);
    }

    for (LocalDate d = walkStart; d <= lastDate; d = d + 1) {
      if (activeDates.contains(d)) {
        streakValue++;
        lastActiveDate = d;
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
          // Streak breaks — save milestone, reset counters
          if (streakValue > 0) {
            brokenStreaks.add(DayScore(lastActiveDate, streakValue));
          }
          if (args.pruneDate != null && d > args.pruneDate!) {
            brokeSincePrune = true;
          }
          streakValue = 0;
          talents = 0;
          counter = 0;
        }
      }
      // Snapshot after processing pruneDate
      if (args.pruneDate != null && d == args.pruneDate && snapshot == null) {
        snapshot = (days: streakValue, talents: talents, counter: counter);
      }
    }

    if (streakValue == 0) {
      if (args.pruneDate != null && brokenStreaks.isNotEmpty) {
        return (date: lastDate, value: 0, talents: 0,
            bridgedDates: <String>{}, brokenStreaks: brokenStreaks,
            anchorSnapshot: null);
      }
      return null;
    }

    // Check trailing gap (lastDate to today)
    final gapToToday = args.today.diff(lastDate) - 1;
    if (gapToToday > 0) {
      if (gapToToday > talents) {
        if (args.pruneDate != null) {
          brokenStreaks.add(DayScore(lastDate, streakValue));
          return (date: lastDate, value: 0, talents: 0,
              bridgedDates: <String>{}, brokenStreaks: brokenStreaks,
              anchorSnapshot: null);
        }
        return null;
      }
      for (int i = 1; i <= gapToToday; i++) {
        bridgedDates.add((lastDate + i).formatIso());
      }
      talents -= gapToToday;
    }

    // Invalidate snapshot if streak broke after pruneDate — the snapshot
    // represents a now-broken streak and should not seed a combined anchor.
    final anchorSnapshot = brokeSincePrune ? null : snapshot;

    return (
      date: lastDate,
      value: streakValue,
      talents: talents,
      bridgedDates: bridgedDates,
      brokenStreaks: brokenStreaks,
      anchorSnapshot: anchorSnapshot,
    );
  }

  /// Build consecutive-day clusters from [dates] and append them to [days].
  static void _addClusters(List<DayScore> days, Iterable<LocalDate> dates) {
    final sorted = dates.toList()..sort();
    if (sorted.isEmpty) return;
    int clusterLen = 1;
    LocalDate lastDate = sorted[0];
    for (int i = 1; i < sorted.length; i++) {
      if (sorted[i].diff(lastDate) == 1) {
        clusterLen++;
      } else {
        days.add(DayScore(lastDate, clusterLen));
        clusterLen = 1;
      }
      lastDate = sorted[i];
    }
    days.add(DayScore(lastDate, clusterLen));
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

  /// Derive talents and counter from a consecutive active day count.
  /// When days >= talentDivisor * talentCap (42), talents are capped and
  /// counter resets to 0 (the exact position within the earning cycle is
  /// unknown for pruned data, so we don't carry a stale counter).
  static ({int talents, int counter}) _deriveTalents(int days) {
    if (days >= talentDivisor * talentCap) {
      return (talents: talentCap, counter: 0);
    }
    return (talents: days ~/ talentDivisor, counter: days % talentDivisor);
  }

  /// Scan backward from [lastDate] to find the earliest date that could be
  /// part of the streak. Stops at [_maxConsecutiveRest]+1 consecutive rest
  /// days (unbridgeable gap). If [earliest] is set, dates before it only
  /// follow consecutive activity (gaps are unreliable beyond that bound).
  static LocalDate _findEarliestStart(
      LocalDate lastDate, Set<LocalDate> activeDates,
      {LocalDate? earliest}) {
    LocalDate result = lastDate;
    int consecutiveRest = 0;
    for (LocalDate d = lastDate - 1; lastDate.diff(d) <= 999; d = d - 1) {
      if (earliest != null && d < earliest) {
        // Beyond reliable window — only follow consecutive activity
        if (!activeDates.contains(d)) break;
        result = d;
        continue;
      }
      if (activeDates.contains(d)) {
        consecutiveRest = 0;
        result = d;
      } else {
        consecutiveRest++;
        if (consecutiveRest > _maxConsecutiveRest) break;
      }
    }
    return result;
  }
}
