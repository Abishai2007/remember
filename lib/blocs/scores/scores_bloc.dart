import 'dart:async';

import 'package:meta/meta.dart';
import 'package:remem_me/services/score_service.dart';
import 'package:repository_core/repository_core.dart';

import '../blocs.dart';

class ScoresBloc extends EntitiesBloc<ScoreEntity, ScoresRepository> {
  final AccountsBloc accountsBloc;
  StreamSubscription accountsSubscription;

  ScoresBloc({
    @required ScoresRepository scoresRepository,
    @required this.accountsBloc,
  }) : super(
            repository: scoresRepository,
            initialState: EntitiesLoadInProgress<ScoreEntity>()) {
    accountsSubscription = accountsBloc.listen((state) {
      if (state is AccountsLoadSuccess) {
        if(state.currentAccount != null) {
          add(EntitiesInitiated<ScoreEntity>(account: state.currentAccount));
        } else {
          add(EntitiesLoaded<ScoreEntity>());
        }
      }
    });
  }

  Stream<EntitiesState<ScoreEntity>> mapEntitiesLoadedToState(
      EntitiesLoaded<ScoreEntity> event) async* {
    yield ScoresLoadSuccess(event.entities,
        totalScore: ScoreService().totalScore(event.entities));
  }

  Stream<EntitiesState<ScoreEntity>> mapEntityAddedToState(
      EntityAdded<ScoreEntity> event) async* {
    /* prevent multiple scoring for the same verse */
    if (!(state as ScoresLoadSuccess).entities.any((score) =>
        score.date == event.entity.date &&
        score.vkey == event.entity.vkey)) {
      final List<ScoreEntity> updatedEntities =
      List.from((state as ScoresLoadSuccess).entities)
        ..add(event.entity);
      yield ScoresLoadSuccess(updatedEntities, totalScore: ScoreService().totalScore(updatedEntities));
      repository.create(event.entity); // todo: 'save' added entity only
    }
  }

  @override
  Future<void> close() {
    accountsSubscription.cancel();
    return super.close();
  }
}
