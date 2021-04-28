import 'dart:async';

import 'package:meta/meta.dart';
import 'package:remem_me/blocs/entities/entities.dart';
import 'package:remem_me/blocs/verses/verses_event.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/verse_service.dart';
import 'package:repository_core/repository_core.dart';

import '../blocs.dart';

class VersesBloc extends EntitiesBloc<Verse, VersesRepository> {
  final AccountsBloc accountsBloc;
  StreamSubscription accountsSubscription;

  VersesBloc({@required versesRepository, @required this.accountsBloc})
      : super(
            repository: versesRepository,
            initialState: EntitiesLoadInProgress<Verse>()) {
    accountsSubscription = accountsBloc.stream.listen(_accountsBlocUpdated);
    // listen() does not replay earlier events -> update with current state
    _accountsBlocUpdated(accountsBloc.state);
  }

  void _accountsBlocUpdated(EntitiesState<AccountEntity> state) {
    if (state is AccountsLoadSuccess) {
      if(state.currentAccount != null) {
        add(EntitiesLoaded<Verse>(account: state.currentAccount));
      } /*else {
        add(EntitiesLoaded<Verse>());
      }*/
    } else if (state is EntitiesLoadFailure<AccountEntity>) {
      add(AccountFailed());
    }
  }


  @override
  Stream<EntitiesState<Verse>> mapEventToState(
      EntitiesEvent<Verse> event) async* {
    yield* super.mapEventToState(event);
    if (event is TagDeleted) {
      yield* _mapTagDeletedToState(event);
    } else if(event is AccountFailed) {
      yield EntitiesLoadFailure<Verse>('Account failed');
    }
  }


  @override
  Stream<EntitiesState<Verse>> mapEntitiesLoadedToState(
      EntitiesLoaded<Verse> event) async* {
    yield EntitiesLoadInProgress();
    var entities = (await repository.readList(account: event.account.id))
        .map<Verse>((VerseEntity entity) => Verse.fromEntity(
        entity,
        due: VerseService().due(
            commit: entity.commit,
            review: entity.review,
            level: entity.level),
        color: VerseService().color(entity.level),
        rank: VerseService().rank(entity.reference, event.account.books)
    )).toList();
    yield EntitiesLoadSuccess(entities);
  }


  Stream<EntitiesState<Verse>> _mapTagDeletedToState(
      TagDeleted event,
      ) async* {
    if (state is EntitiesLoadSuccess<Verse>) {
      final updatedVerses = (state as EntitiesLoadSuccess<Verse>).entities
          .where((verse) => verse.tags.containsKey(event.tagId))
          .map((verse) {
        final tags = new Map.of(verse.tags);
        tags.remove(event.tagId);
        return verse.copyWith(tags: tags);  // todo: batch update
      }).toList();
      yield* mapEntitiesUpdatedToState(EntitiesUpdated(updatedVerses));
    }
  }


  @override
  Future<void> close() {
    accountsSubscription.cancel();
    return super.close();
  }
}
