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

  static ({LocalDate date, int value})? getStreak(
      ({List<ScoreEntity> scores, LocalDate today}) args) {
    var scores = args.scores.where((score) => !score.deleted).toList();
    if (scores.isEmpty) return null; // RETURN
    final lastDate = scores[scores.length - 1].date;
    if (lastDate + 1 < args.today) return null; // RETURN
    int streak = 0;
    for (int i = scores.length - 1; i >= 0; i--) {
      final expectedDate = lastDate - streak;
      if (scores[i].date == expectedDate) {
        if (scores[i].vkey == 'days') {
          // merged streak
          streak = streak + scores[i].change;
          break;
        }
        streak++;
      } else if (scores[i].date < expectedDate) {
        // streak broken
        break;
      }
    }
    return (date: lastDate, value: streak);
  }
}
