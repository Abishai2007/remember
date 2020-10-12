import 'package:repository_core/repository_core.dart';


class ScoreService {
  static final ScoreService _instance = ScoreService._internal();

  factory ScoreService() {
    return _instance;
  }

  ScoreService._internal();

  int numActive(List<Verse> verses) {
    return verses.where((verse) => !verse.due).toList().length;
  }

  int numDue(List<Verse> verses) {
    return verses.where((verse) => verse.due).toList().length;
  }
}