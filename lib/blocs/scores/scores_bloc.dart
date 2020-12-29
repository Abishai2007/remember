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
        add(EntitiesInitiated<ScoreEntity>(account: state.currentAccount.id));
      }
    });
  }

  Stream<EntitiesState<ScoreEntity>> mapEntitiesLoadedToState(
      EntitiesLoaded<ScoreEntity> event) async* {
    yield ScoresLoadSuccess(event.entities,
        totalScore: ScoreService().totalScore(event.entities));
  }

  @override
  Future<void> close() {
    accountsSubscription.cancel();
    return super.close();
  }
}
