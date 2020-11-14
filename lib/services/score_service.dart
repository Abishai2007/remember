import 'package:remem_me/models/models.dart';
import 'package:repository_core/repository_core.dart';

import 'verse_service.dart';


class ScoreService {
  static final ScoreService _instance = ScoreService._internal();

  factory ScoreService() {
    return _instance;
  }

  ScoreService._internal();

  int numActive(List<Verse> verses) {
    return verses.where((verse) => VerseService().due(verse) == null).toList().length;
  }

  int numDue(List<Verse> verses) {
    return verses.where((verse) => VerseService().due(verse) != null).toList().length;
  }
}