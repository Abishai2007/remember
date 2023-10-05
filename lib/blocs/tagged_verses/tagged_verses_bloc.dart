import 'dart:async';
import 'dart:isolate';

import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/verse_service.dart';
import 'package:repository/repository.dart';
import 'package:rxdart/rxdart.dart';

import '../blocs.dart';

class TaggedVersesBloc extends Bloc<TaggedVersesEvent, TaggedVersesState> {
  late VersesBloc versesBloc;
  late TagsBloc tagsBloc;
  late StreamSubscription versesSubscription;
  late StreamSubscription tagsSubscription;
  late StreamSubscription currentAccountSubscription;

  TaggedVersesBloc() : super(InitialTaggedVersesState()) {
    versesBloc = di.get<VersesBloc>();
    tagsBloc = di.get<TagsBloc>();
    on<TaggedVersesEvent>(
        (event, emit) => emit.forEach(mapEventToState(event),
            onData: (TaggedVersesState result) => result),
        transformer: sequential()); // process events sequentially
    versesSubscription = versesBloc.stream
        .startWith(versesBloc.state)
        .listen(_versesBlocUpdated);
    tagsSubscription =
        tagsBloc.stream.startWith(tagsBloc.state).listen(_tagsBlocUpdated);
    currentAccountSubscription = di
        .get<CurrentAccount>()
        .stream
        .distinct(
            (prev, next) => prev?.id != next?.id || prev?.canon == next?.canon)
        .listen((_) => add(BooksReloaded()));
  }

  void _tagsBlocUpdated(EntitiesState<TagEntity>? state) {
    if (state is EntitiesLoadSuccess<TagEntity>) {
      if (state.isUpdating) {
        add(TagsUpdated());
      } else {
        add(TagsLoaded(state.entities));
      }
    } else if (state is EntitiesLoadFailure<TagEntity>) {
      add(TagsLoaded([])); // fail silently
    }
  }

  void _versesBlocUpdated(EntitiesState<VerseEntity>? state) {
    if (state is EntitiesLoadSuccess<VerseEntity>) {
      if (state.isUpdating) {
        add(VersesUpdated());
      } else {
        add(VersesLoaded(state.entities));
      }
    } else if (state is EntitiesLoadInProgress<VerseEntity>) {
      add(TaggedVersesReloaded());
    } else if (state is EntitiesLoadFailure<VerseEntity>) {
      add(VersesFailed());
    }
  }

  Stream<TaggedVersesState> mapEventToState(TaggedVersesEvent event) async* {
    if (event is VersesUpdated) {
      yield* _mapUpdatedToState();
    } else if (event is TagsUpdated) {
      yield* _mapUpdatedToState();
    } else if (event is VersesLoaded) {
      yield* _mapVersesLoadedToState(event);
    } else if (event is TagsLoaded) {
      yield* _mapTagsLoadedToState(event);
    } else if (event is TaggedVersesReloaded) {
      yield* _mapTaggedVersesReloadedToState();
    } else if (event is BooksReloaded) {
      yield* _mapBooksReloadedToState();
    } else if (event is VersesFailed) {
      yield TaggedVersesFailure();
    }
  }

  Stream<TaggedVersesState> _mapTaggedVersesReloadedToState() async* {
    yield TaggedVersesInProgress();
  }

  Stream<TaggedVersesState> _mapUpdatedToState() async* {
    final state = this.state;
    if (state is TaggedVersesSuccess) {
      yield state.copyWith(isUpdating: true);
    }
  }

  Stream<TaggedVersesState> _mapVersesLoadedToState(
    VersesLoaded event,
  ) async* {
    if (tagsBloc.state is EntitiesLoadSuccess<TagEntity>) {
      debugPrint(
          '$runtimeType._mapVersesLoadedToState for ${event.runtimeType} at ${DateTime.now()}');
      final stopwatch = Stopwatch()..start();
      final resultState = await _taggedVersesLoadSuccess(
          (tagsBloc.state as EntitiesLoadSuccess<TagEntity>).entities,
          event.verses);
      debugPrint(
          '$runtimeType._mapVersesLoadedToState executed in ${stopwatch.elapsed}');
      debugPrint(
          '$runtimeType._mapVersesLoadedToState ended at ${DateTime.now()}');
      yield resultState;
    } else if (tagsBloc.state is EntitiesLoadFailure<TagEntity>) {
      yield await _taggedVersesLoadSuccess([], event.verses); // fail silently
    }
  }

  Stream<TaggedVersesState> _mapTagsLoadedToState(
    TagsLoaded event,
  ) async* {
    if (versesBloc.state is EntitiesLoadSuccess<VerseEntity>) {
      yield await _taggedVersesLoadSuccess(event.tags,
          (versesBloc.state as EntitiesLoadSuccess<VerseEntity>).entities);
    }
  }

  Stream<TaggedVersesState> _mapBooksReloadedToState() async* {
    final versesState = versesBloc.state;
    final tagsState = tagsBloc.state;
    if (versesState is EntitiesLoadSuccess<VerseEntity> &&
        tagsState is EntitiesLoadSuccess<TagEntity>) {
      yield await _taggedVersesLoadSuccess(
          tagsState.entities, versesState.entities);
    }
  }

  Future<TaggedVersesSuccess> _taggedVersesLoadSuccess(
      List<TagEntity> tags, List<VerseEntity> entities) async {
    debugPrint('$runtimeType._taggedVersesLoadSuccess A at ${DateTime.now()}');
    final books = di.get<CurrentAccount>().books;
    final reviewLimit = di.get<CurrentAccount>().reviewLimit;
    final reviewFrequency = di.get<CurrentAccount>().reviewFrequency;
    final deviceId = di.get<Settings>().deviceId;
    final verses = await Isolate.run(() => VerseService.fromEntities(
          entities,
          books: books,
          reviewLimit: reviewLimit,
          reviewFrequency: reviewFrequency,
          deviceId: deviceId,
        ));
    debugPrint('$runtimeType._taggedVersesLoadSuccess B at ${DateTime.now()}');
    final nonEmptyTags =
        _mapVersesToTags(verses, tags).where((tag) => tag.size! > 0).toList();
    debugPrint('$runtimeType._taggedVersesLoadSuccess C at ${DateTime.now()}');
    final taggedVerses = _mapTagsToVerses(nonEmptyTags, verses);
    debugPrint('$runtimeType._taggedVersesLoadSuccess D at ${DateTime.now()}');
    return TaggedVersesSuccess(verses: taggedVerses, tags: nonEmptyTags);
  }

  List<Verse> _mapTagsToVerses(List<TagEntity> tags, List<Verse> verses) {
    if (verses.isNotEmpty && tags.isNotEmpty) {
      return verses
          .map((verse) => verse.copyWith(tags: _tagsOfVerse(verse, tags)))
          .toList();
    } else {
      return verses;
    }
  }

  Map<int, String?> _tagsOfVerse(Verse verse, List<TagEntity> tags) {
    final Map<int, TagEntity?> tagsMap = {for (var tag in tags) tag.id: tag};
    final entries = verse.tags.entries
        .where((entry) => tagsMap[entry.key] != null)
        .map((entry) =>
            MapEntry<int, String?>(entry.key, tagsMap[entry.key]!.text));
    return Map.fromEntries(entries);
  }

  List<Tag> _mapVersesToTags(List<Verse> verses, List<TagEntity> tags) {
    return tags.map((tag) {
      return Tag.fromEntity(tag,
          size:
              verses.where((verse) => verse.tags.keys.contains(tag.id)).length);
    }).toList();
  }

  @override
  Future<void> close() {
    versesSubscription.cancel();
    tagsSubscription.cancel();
    currentAccountSubscription.cancel();
    return super.close();
  }
}
