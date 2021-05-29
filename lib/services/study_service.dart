import 'package:remem_me/models/models.dart';
import 'package:repository_core/repository_core.dart';


class ScoreService {
  static final ScoreService _instance = ScoreService._internal();

  factory ScoreService() {
    return _instance;
  }

  ScoreService._internal();
}