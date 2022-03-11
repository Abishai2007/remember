import 'package:collection/collection.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/text_service.dart';
import 'package:remem_me/services/verse_service.dart';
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

  int totalScore(List<int> levelScores) {
    return levelScores.fold(0, (prev, element) => prev + element);
  }

  List<int> scoreLevels(List<Verse> verses) {
    final result = <int?>[];
    verses.forEach((verse) {
      final change = TextService().countWordsOfText(verse.passage);
      if (verse.level > result.length) result.length = verse.level;
      if (result[verse.level - 1] == null) {
        result[verse.level - 1] = change;
      } else {
        result[verse.level - 1] = result[verse.level - 1]! + change;
      }
    });
    return result.map((value) => value ?? 0).toList();
  }

  Map<String, DayScore> scoreDays(List<ScoreEntity> scores) {
    final result = <String, DayScore>{};
    scores.forEach((score) {
      final key = DateService().formatIso(score.date);
      if (result[key] == null) {
        result[key] = DayScore(score.date, score.change);
      } else {
        result[key] = result[key]!.add(score.change);
      }
    });
    return result;
  }

  Map<String, DayScore> rangeDays(Map<String, DayScore> scores, int length) {
    var date = DateService().today.subtract(Duration(days: length));
    final result = <String, DayScore>{};
    for (int i = 0; i <= length; i++) {
      final key = DateService().formatIso(date);
      result[key] = DayScore(date, scores[key]?.change ?? 0);
      date = date.add(Duration(days: 1));
    }
    return result;
  }

  List<DayScore> sortByHighest(List<DayScore> entries) {
    return entries.sorted((a, b) => -a.change.compareTo(b.change)).toList();
  }
}
