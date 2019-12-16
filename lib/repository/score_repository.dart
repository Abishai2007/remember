import 'package:remem_me/dao/score_dao.dart';
import 'package:remem_me/database/database.dart';

/// Proxy bridge between different data sources
class ScoreRepository {
  ScoreRepository._constructor();
  static final ScoreRepository _instance = ScoreRepository._constructor();
  static ScoreRepository get instance => _instance;
  final ScoresDao dao = ScoresDao(UserDatabase());

  Function(int) get list => dao.getScores;

  Function(ScoresCompanion) get create => dao.createEntry;

  Function(int, int) get read => dao.readEntry;

  Function(ScoresCompanion) get update => dao.updateEntry;

}
