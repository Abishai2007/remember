import 'dart:async';

import 'package:collection/src/iterable_extensions.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/services/score_service.dart';
import 'package:repository/repository.dart';

import '../blocs.dart';

class ScoresBloc extends EntitiesBloc<ScoreEntity, ScoresRepository> {
  final AccountsBloc accountsBloc;
  late StreamSubscription accountsSubscription;

  ScoresBloc({
    required ScoresRepository scoresRepository,
    required this.accountsBloc,
  }) : super(
            repository: scoresRepository,
            initialState: InitialEntitiesState<ScoreEntity>()) {
    accountsSubscription =
        accountsBloc.stream.distinct(_accountsStateEquals).listen((state) {
      if (state is AccountsLoadSuccess) {
        if (state.current != null) {
          add(EntitiesLoaded<ScoreEntity>(account: state.current));
        } else {
          add(AccountFailed<ScoreEntity>());
        }
      } else if (state is EntitiesLoadFailure<AccountEntity>) {
        add(AccountFailed<ScoreEntity>());
      }
    });
  }

  @override
  Stream<EntitiesState<ScoreEntity>> mapEntitiesLoadedToState(
      EntitiesLoaded<ScoreEntity> event) async* {
    yield EntitiesLoadInProgress<ScoreEntity>();
    try {
      var entities = await repository.readList(accountId: event.account?.id);
      yield ScoresLoadSuccess(entities,
          totalScore: ScoreService().totalScore(entities));
    } on MessageException {
      yield EntitiesLoadFailure<ScoreEntity>('RemoteException');
    }
  }

  @override
  Stream<EntitiesState<ScoreEntity>> mapEntitiesAddedToState(
      EntitiesAdded<ScoreEntity> event) async* {
    /* prevent multiple scoring for the same verse */
    final newScores = event.entities
        .where((newScore) => !(state as ScoresLoadSuccess).entities.any(
            (score) =>
                score.date == newScore.date && score.vkey == newScore.vkey))
        .toList();
    if (newScores.isNotEmpty) {
      final List<ScoreEntity> allScores =
          (state as ScoresLoadSuccess).entities + event.entities;
      yield ScoresLoadSuccess(allScores,
          totalScore: ScoreService().totalScore(allScores));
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

  bool _accountsStateEquals(
      EntitiesState<AccountEntity> prev, EntitiesState<AccountEntity> next) {
    if (prev is AccountsLoadSuccess &&
        next is AccountsLoadSuccess &&
        prev.current?.id == next.current?.id) {
      return true;
    } else {
      return prev == next;
    }
  }

  @override
  List<ScoreEntity> sort(List<ScoreEntity> entities) {
    return entities.sortedBy((entity) => entity.date);
  }
}
