import 'package:collection/collection.dart';
import 'package:remem_me/models/models.dart';
import 'package:repository/repository.dart';

class ScoreService {
  static final ScoreService _instance = ScoreService._internal();

  factory ScoreService() {
    return _instance;
  }

  ScoreService._internal();

  int numActive(List<Verse> verses) {
    return verses.where((verse) => verse.due == null).toList().length;
  }

  int numDue(List<Verse> verses) {
    return verses.where((verse) => verse.due != null).toList().length;
  }

  int totalScore(List<ScoreEntity> scores) {
    return scores.fold(0, (prev, element) => prev + element.change);
  }

  Map<DateTime, int> dayScores(List<ScoreEntity> scores) {
    final result = <DateTime, int>{};
    scores.forEach((score) {
      result[score.date] = (result[score.date] ?? 0) + score.change;
    });
    return result;
  }

  List<MapEntry<DateTime, int>> sortByHighest(
      List<MapEntry<DateTime, int>> entries) {
    return entries.sorted((a, b) => -a.value.compareTo(b.value)).toList();
  }
}
