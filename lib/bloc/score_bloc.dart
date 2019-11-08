import 'package:remem_me/model/score.dart';
import 'package:remem_me/repository/score_repository.dart';
import 'package:rxdart/rxdart.dart';

import 'bloc_provider.dart';
import 'preference_bloc.dart';

/// Business logic for score page
class ScoreBloc extends BlocBase {
  ScoreBloc(this.prefs) {
    setScores([]);
    fetchScores();
  }

  final _scoreRepository = ScoreRepository.instance;
  final PreferenceBloc prefs;

  @override
  void dispose() {
    _scoreController.close();
  }


  // CONTROLLERS

  final _scoreController = BehaviorSubject<List<Score>>();

  // STREAMS

  Observable<List<Score>> get list$ => _scoreController.stream;

  // SINKS

  Function(List<Score>) get setScores => _scoreController.sink.add;

  fetchScores() async {
    final int collectionId = prefs.getInt('prefCurrentCollection');
    if(collectionId != null) {
      final scores = await _scoreRepository.list(collectionId);
      setScores(scores);
    }

}
}