import 'package:repository/repository.dart';
import 'package:time_machine/time_machine.dart';

class HasReachedGoalArgs {
  final List<ScoreEntity> prevScores;
  final List<ScoreEntity> nextScores;
  final LocalDate day;
  final int goal;

  HasReachedGoalArgs(this.prevScores, this.nextScores, this.day, this.goal);
}

abstract class ScoreUtil {
  static int dayScore(List<ScoreEntity> scores, LocalDate day) {
    return scores
        .where((score) => score.date == day)
        .fold<int>(0, (acc, score) => acc + score.change);
  }

  static bool hasReachedGoal(HasReachedGoalArgs args) {
    return dayScore(args.prevScores, args.day) < args.goal &&
        dayScore(args.nextScores, args.day) >= args.goal;
  }
}
