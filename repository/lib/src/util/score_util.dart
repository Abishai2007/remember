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

  /// Gets the current streak from a list of scores
  /// Handles the case where multiple merged streaks might exist
  static ScoreEntity? getStreak(({List<ScoreEntity> scores, LocalDate today}) args) {
    var scores = args.scores.where((score) => !score.deleted).toList();
    if (scores.isEmpty) return null; // RETURN

    // Get the last date (assuming scores are already sorted)
    final lastDate = scores.last.date;
    if (lastDate + 1 < args.today) return null; // RETURN

    int streak = 0;
    var date = lastDate;

    // Find all merged streak entries
    final mergedStreaks = scores.where((s) => s.vkey == 'days' && !s.deleted).toList();

    // Group regular scores by date using existing scoreDays method
    final regularScoresByDay = scoreDays(scores.where((s) => s.vkey != 'days'));

    // Start from the most recent date and go backward
    while (true) {
      // Check if we have any activity on this day
      final key = date.formatIso();
      final hasActivity = regularScoresByDay.containsKey(key);

      // Check for merged streaks on this day
      final mergedStreaksForDay = mergedStreaks.where((s) => s.date == date).toList();

      if (hasActivity) {
        streak++;
        date = date - 1; // Move to previous day
      } else if (mergedStreaksForDay.isNotEmpty) {
        // If no activity but we have merged streak(s), add their values and break
        for (var mergedStreak in mergedStreaksForDay) {
          // Important: Don't subtract 1 here as we haven't counted this day yet
          streak += mergedStreak.change;
        }
        break;
      } else {
        // No activity and no merged streaks for this day, streak is broken
        break;
      }
    }

    return ScoreEntity(
        accountId: scores.first.accountId,
        vkey: 'days',
        date: lastDate,
        change: streak);
  }

  /// Creates a new merged streak entity and marks old streak entities as deleted
  /// Returns a tuple of (new streak entity, list of streak entities to mark as deleted)
  static ({ScoreEntity newStreak, List<ScoreEntity> toDelete}) mergeStreaks(
      {required List<ScoreEntity> scores, required LocalDate today}) {
    // Get the current streak calculation
    final currentStreak = getStreak((scores: scores, today: today));
    if (currentStreak == null) {
      return (newStreak: ScoreEntity(
        accountId: scores.isNotEmpty ? scores.first.accountId : 1,
        vkey: 'days',
        date: today,
        change: 1
      ), toDelete: []);
    }

    // Find all existing 'days' entries to mark as deleted
    final daysEntries = scores
        .where((score) => score.vkey == 'days' && !score.deleted)
        .toList();

    // Create a new streak entity with the latest calculation
    final newStreak = ScoreEntity(
      accountId: currentStreak.accountId,
      vkey: 'days',
      date: today, // Always use today's date for the merged streak
      change: currentStreak.change
    );

    return (newStreak: newStreak, toDelete: daysEntries);
  }
}
