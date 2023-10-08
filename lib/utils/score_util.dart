import 'package:repository/repository.dart';
import 'package:time_machine/time_machine.dart';

class ScoreUtil {
  static int dayScore(List<ScoreEntity> scores, LocalDate day) {
    return scores
        .where((score) => score.date == day)
        .fold<int>(0, (acc, score) => acc + score.change);
  }

  static bool hasReachedGoal(List<ScoreEntity> prevScores,
      List<ScoreEntity> nextScores, LocalDate day, int goal) {
    return dayScore(prevScores, day) < goal && dayScore(nextScores, day) >= goal;
  }
}
