import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:remem_me/blocs/verses/verses_event.dart';
import 'package:remem_me/services/verse_service.dart';
import 'package:repository/repository.dart';

import '../../models/verse.dart';
import '../../utils/verse_util.dart';
import '../blocs.dart';

class VersesBloc extends EntitiesBloc<VerseEntity, Verse> {

  VersesBloc()
      : super(
            repository: di.get<EntitiesRepository<VerseEntity>>(),
            initialState: const InitialEntitiesState<VerseEntity>()) {
    subscribeToAccountChange();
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
    if (state is EntitiesLoadSuccess<Verse>) {
      final updatedVerses = (state as EntitiesLoadSuccess<Verse>)
          .items
          .where((verse) => verse.tags.containsKey(event.tagId))
          .map((verse) {
        final tags = Map.of(verse.tags);
        tags.remove(event.tagId);
        return verse.copyWith(tags: tags); // todo: batch update
      }).toList();
      yield* mapEntitiesUpdatedToState(
          EntitiesUpdated<VerseEntity>(updatedVerses));
    }
  }

  @override
  Future<Iterable<Verse>> toModels(Iterable<VerseEntity> entities) {
    return VerseService().fromEntities(entities);
  }

  @override
  List<Verse> toSorted(Iterable<Verse> items) {
    return items.toSet().toList();
  }

}
