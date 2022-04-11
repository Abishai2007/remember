import 'dart:async';

import 'package:collection/collection.dart';
import 'package:app_core/app_core.dart';
import 'package:remem_me/services/score_service.dart';
import 'package:repository/repository.dart';

import '../blocs.dart';

class ScoresBloc extends EntitiesBloc<ScoreEntity, ScoresRepository> {
  late CurrentAccount currentAccount;
  late StreamSubscription accountsSubscription;

  ScoresBloc({
    required ScoresRepository scoresRepository,
  }) : super(
            repository: scoresRepository,
            initialState: InitialEntitiesState<ScoreEntity>()) {
    currentAccount = inject<CurrentAccount>();
    accountsSubscription = currentAccount.stream
        .listen(onCurrentAccountChange);
    // listen() does not replay earlier events -> update with current state
    onCurrentAccountChange(currentAccount.state);
  }

  @override
  Stream<EntitiesState<ScoreEntity>> mapEntitiesAddedToState(
      EntitiesAdded<ScoreEntity> event) async* {
    /* prevent multiple scoring for the same verse */
    final newScores = event.entities
        .where((newScore) => !(state as EntitiesLoadSuccess<ScoreEntity>)
            .entities
            .any((score) =>
                score.date == newScore.date && score.vkey == newScore.vkey))
        .toList();
    if (newScores.isNotEmpty) {
      final prevScores = (state as EntitiesLoadSuccess<ScoreEntity>).entities;
      final List<ScoreEntity> allScores = prevScores + event.entities;
      ScoreService().showIfGoalReached(prevScores, allScores);
      yield EntitiesLoadSuccess<ScoreEntity>(allScores);
      if (event.persist) {
        repository.createList(
            newScores); // todo: EntitiesUpdateInProgress, EntitiesUpdateFailure
      }
    }
  }

  @override
  Future<void> close() {
    accountsSubscription.cancel();
    return super.close();
  }

  @override
  List<ScoreEntity> sort(List<ScoreEntity> entities) {
    return entities.sortedBy((entity) => entity.date);
  }
}
