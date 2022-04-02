import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:remem_me/blocs/verses/verses_event.dart';
import 'package:remem_me/services/home_widget_service.dart';
import 'package:repository/repository.dart';

import '../blocs.dart';

class VersesBloc extends EntitiesBloc<VerseEntity, VersesRepository> {
  final AccountsBloc accountsBloc;
  late StreamSubscription accountsSubscription;
  late StreamSubscription homeWidgetSubscription;

  VersesBloc({required versesRepository, required this.accountsBloc})
      : super(
            repository: versesRepository,
            initialState: InitialEntitiesState<VerseEntity>()) {
    accountsSubscription = accountsBloc.stream
        .distinct(_accountsStateEquals)
        .listen(_accountsBlocUpdated);
    // listen() does not replay earlier events -> update with current state
    _accountsBlocUpdated(accountsBloc.state);
    homeWidgetSubscription = this.stream.listen((state) {
      if (!kIsWeb && state is EntitiesLoadSuccess<VerseEntity>) {
        HomeWidgetService().updateStackWidget(state.entities);
      }
    });
  }

  @override
  Stream<EntitiesState<VerseEntity>> mapEventToState(
      EntitiesEvent<VerseEntity> event) async* {
    yield* super.mapEventToState(event);
    if (event is TagDeleted) {
      yield* _mapTagDeletedToState(event);
    }
  }

  void _accountsBlocUpdated(EntitiesState<AccountEntity>? state) {
    if (state is AccountsLoadSuccess) {
      if (state.current != null) {
        add(EntitiesLoaded<VerseEntity>(account: state.current));
      } else {
        add(AccountFailed<VerseEntity>());
      }
    } else if (state is EntitiesLoadFailure<AccountEntity>) {
      add(AccountFailed<VerseEntity>());
    }
  }

  Stream<EntitiesState<VerseEntity>> _mapTagDeletedToState(
    TagDeleted event,
  ) async* {
    if (state is EntitiesLoadSuccess<VerseEntity>) {
      final updatedVerses = (state as EntitiesLoadSuccess<VerseEntity>)
          .entities
          .where((verse) => verse.tags.containsKey(event.tagId))
          .map((verse) {
        final tags = new Map.of(verse.tags);
        tags.remove(event.tagId);
        return verse.copyWith(
            tags: tags); // todo: batch update
      }).toList();
      yield* mapEntitiesUpdatedToState(
          EntitiesUpdated<VerseEntity>(updatedVerses));
    }
  }

  @override
  Future<void> close() {
    accountsSubscription.cancel();
    homeWidgetSubscription.cancel();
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
  List<VerseEntity> sort(List<VerseEntity> entities) {
    return entities;
  }
}
