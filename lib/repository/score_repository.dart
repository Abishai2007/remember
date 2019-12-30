import 'package:moor/moor.dart';
import 'package:remem_me/dao/score_dao.dart';
import 'package:remem_me/database/database.dart';

/// Proxy bridge between different data sources
class ScoreRepository {
  ScoreRepository._constructor();
  static final ScoreRepository _instance = ScoreRepository._constructor();
  static ScoreRepository get instance => _instance;
  final ScoresDao dao = ScoresDao(UserDatabase());

  Function(int) get list => dao.getScores;

  Future<int> Function(Insertable<Score>) get create => dao.createEntry;

  Future<Score> Function(int, int) get read => dao.readEntry;

  Future<bool> Function(Score) get update => dao.updateEntry;

}
