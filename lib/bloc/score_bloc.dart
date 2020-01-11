import 'package:remem_me/database/database.dart';
import 'package:remem_me/repository/score_repository.dart';
import 'package:rxdart/rxdart.dart';

import 'preference_bloc.dart';

/// Business logic for score page
class ScoreBloc {
  ScoreBloc(this.prefs) {
    setScores([]);
    fetchScores();
  }

  final _scoreRepository = ScoreRepository.instance;
  final PreferenceBloc prefs;

  void dispose() {
    _scoreController.close();
  }


  // CONTROLLERS

  final _scoreController = BehaviorSubject<List<Score>>();

  // STREAMS

  Stream<List<Score>> get list$ => _scoreController.stream;

  // SINKS

  Function(List<Score>) get setScores => _scoreController.sink.add;

  fetchScores() async {
    final String deckId = prefs.getString('prefCurrentDeck');
    if(deckId != null) {
      final scores = await _scoreRepository.list(deckId);
      setScores(scores);
    }

}
}