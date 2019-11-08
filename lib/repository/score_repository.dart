import 'package:remem_me/dao/score_dao.dart';
import 'package:remem_me/model/score.dart';

/// Proxy bridge between different data sources
class ScoreRepository {
  ScoreRepository._constructor();
  static final ScoreRepository _instance = ScoreRepository._constructor();
  static ScoreRepository get instance => _instance;
  final ScoreDao dao = ScoreDao();

  Function(int) get list => dao.getScores;

  Function(Score) get create => dao.create;

  Function(int, int) get read => dao.read;

  Function(Score) get update => dao.update;

}
