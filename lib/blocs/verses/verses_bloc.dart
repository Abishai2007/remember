import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:remem_me/blocs/verses/verses_event.dart';
import 'package:remem_me/services/verse_service.dart';
import 'package:repository/repository.dart';

import '../../models/verse.dart';
import '../blocs.dart';

class VersesBloc extends EntitiesBloc<VerseEntity, Verse> {
  late StreamSubscription canonChangeSubscription;

  VersesBloc()
      : super(
            repository: di.get<EntitiesRepository<VerseEntity>>(),
            initialState: const InitialEntitiesState<VerseEntity>()) {
    subscribeToAccountChange();
    canonChangeSubscription = di
        .get<CurrentAccount>()
        .stream
        .distinct(
            (prev, next) => prev?.id != next?.id || prev?.canon == next?.canon)
        .listen((_) => add(BooksReloaded()));
  }

  @override
  Stream<EntitiesState<VerseEntity>> mapEventToState(
      EntitiesEvent<VerseEntity> event) async* {
    yield* super.mapEventToState(event);
    if (event is TagDeleted) {
      yield* _mapTagDeletedToState(event);
    } else if (event is BooksReloaded) {
      yield* _mapBooksReloadedToState();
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

  Stream<EntitiesState<VerseEntity>> _mapBooksReloadedToState() async* {
    final state = this.state;
    if (state is EntitiesLoadSuccess<Verse>) {
      yield state.copyWith(isUpdating: true);
      final verses = await VerseService().fromEntities(state.items);
      yield EntitiesLoadSuccess<Verse>(verses);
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

  @override
  Future<void> close() {
    canonChangeSubscription.cancel();
    return super.close();
  }

}
