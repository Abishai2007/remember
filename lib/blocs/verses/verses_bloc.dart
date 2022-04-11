import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:remem_me/blocs/verses/verses_event.dart';
import 'package:remem_me/services/home_widget_service.dart';
import 'package:repository/repository.dart';

import '../blocs.dart';

class VersesBloc extends EntitiesBloc<VerseEntity, VersesRepository> {
  late CurrentAccount currentAccount;
  late StreamSubscription accountsSubscription;
  late StreamSubscription homeWidgetSubscription;

  VersesBloc({required versesRepository})
      : super(
            repository: versesRepository,
            initialState: InitialEntitiesState<VerseEntity>()) {
    currentAccount = inject<CurrentAccount>();
    accountsSubscription = currentAccount.stream
        .listen(onCurrentAccountChange);
    // listen() does not replay earlier events -> update with current state
    // todo: onCurrentAccountChange(accountsBloc.state);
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

  @override
  List<VerseEntity> sort(List<VerseEntity> entities) {
    return entities;
  }
}
