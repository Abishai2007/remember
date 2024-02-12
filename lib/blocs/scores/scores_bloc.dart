import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:collection/collection.dart';
import 'package:logging/logging.dart';
import 'package:remem_me/services/score_service.dart';
import 'package:repository/repository.dart';

import '../blocs.dart';

class ScoresBloc extends EntitiesBloc<ScoreEntity, ScoreEntity> {
  static final _log = Logger('ScoresBloc');

  ScoresBloc() : super(
            repository: di<EntitiesRepository<ScoreEntity>>(),
            initialState: const InitialEntitiesState<ScoreEntity>()) {
    subscribeToAccountSelected();
  }

  @override
  Stream<EntitiesState<ScoreEntity>> mapEntitiesAddedToState(
      EntitiesAdded<ScoreEntity> event) async* {
    _log.fine('$runtimeType.mapEntitiesAddedToState for ${event.runtimeType}');
    /* prevent multiple scoring for the same verse */
    final newScores = event.entities
        .where((newScore) => !(state as EntitiesLoadSuccess<ScoreEntity>)
            .items
            .any((score) =>
                score.date == newScore.date && score.vkey == newScore.vkey))
        .toList();
    if (newScores.isNotEmpty) {
      _log.fine('$runtimeType.mapEntitiesAddedToState new scores added');
      final prevScores = (state as EntitiesLoadSuccess<ScoreEntity>).items;
      final List<ScoreEntity> allScores = prevScores + event.entities;
      ScoreService().showIfGoalReached(prevScores, allScores);
      _log.fine('$runtimeType.mapEntitiesAddedToState shown if goal reached');
      yield EntitiesLoadSuccess<ScoreEntity>(allScores);
      if (event.persist) {
        repository.createList(
            newScores); // todo: EntitiesUpdateInProgress, EntitiesUpdateFailure
      }
    }
  }

  @override
  Future <List<ScoreEntity>> toSorted(Iterable<ScoreEntity> items) async {
    return items.toSet().sortedBy((it) => it.date);
  }

  @override
  Future<List<ScoreEntity>> toModels(Iterable<ScoreEntity> entities) {
    return Future.value(entities.toList());
  }
}
