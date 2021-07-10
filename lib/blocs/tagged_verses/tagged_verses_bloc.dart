import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:remem_me/blocs/entities/entities.dart';
import 'package:remem_me/blocs/tagged_verses/tagged_verses.dart';
import 'package:remem_me/blocs/verses/verses.dart';
import 'package:remem_me/models/models.dart';
import 'package:repository_core/repository_core.dart';

import '../blocs.dart';

class TaggedVersesBloc extends Bloc<TaggedVersesEvent, TaggedVersesState> {
  final VersesBloc versesBloc;
  final TagsBloc tagsBloc;
  StreamSubscription versesSubscription;
  StreamSubscription tagsSubscription;

  TaggedVersesBloc({@required this.versesBloc, @required this.tagsBloc})
      : super(TaggedVersesLoadInProgress()) {
    versesSubscription = versesBloc.stream.listen(_versesBlocUpdated);
    tagsSubscription = tagsBloc.stream.listen(_tagsBlocUpdated);
    _versesBlocUpdated(versesBloc.state);
    _tagsBlocUpdated(tagsBloc.state);
  }

  void _tagsBlocUpdated(EntitiesState<TagEntity> state) {
    if (state is EntitiesLoadSuccess<TagEntity>) {
      if(state.isUpdating) {
        add(TagsUpdated());
      } else {
        add(TagsLoaded(state.entities));
      }
    }
  }

  void _versesBlocUpdated(EntitiesState<Verse> state) {
    if (state is EntitiesLoadSuccess<Verse>) {
      if(state.isUpdating) {
        add(VersesUpdated());
      } else {
        add(VersesLoaded(state.entities));
      }
    } else if (state is EntitiesLoadInProgress<Verse>) {
      add(TaggedVersesReloaded());
    } else if (state is EntitiesLoadFailure<Verse>) {
      add(VersesFailed());
    }
  }

  @override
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
    } else if (event is VersesFailed) {
      yield TaggedVersesFailure();
    }
  }

  Stream<TaggedVersesState> _mapTaggedVersesReloadedToState() async* {
    yield TaggedVersesLoadInProgress();
  }

  Stream<TaggedVersesState> _mapUpdatedToState() async* {
    final _state = state;
    if(_state is TaggedVersesLoadSuccess) {
      yield _state.copyWith(isUpdating: true);
    }
  }

  Stream<TaggedVersesState> _mapVersesLoadedToState(
    VersesLoaded event,
  ) async* {
    if (tagsBloc.state is EntitiesLoadSuccess<TagEntity>) {
      yield _taggedVersesLoadSuccess(
          (tagsBloc.state as EntitiesLoadSuccess<TagEntity>).entities,
          event.verses);
    }
  }

  Stream<TaggedVersesState> _mapTagsLoadedToState(
    TagsLoaded event,
  ) async* {
    if (versesBloc.state is EntitiesLoadSuccess<Verse>) {
      yield _taggedVersesLoadSuccess(event.tags,
          (versesBloc.state as EntitiesLoadSuccess<Verse>).entities);
    }
  }

  TaggedVersesLoadSuccess _taggedVersesLoadSuccess(
      List<TagEntity> tags, List<Verse> verses) {
    final nonEmptyTags =
        _mapVersesToTags(verses, tags).where((tag) => tag.size > 0).toList();
    return TaggedVersesLoadSuccess(
      verses: _mapTagsToVerses(nonEmptyTags, verses),
      tags: nonEmptyTags,
    );
  }

  List<Verse> _mapTagsToVerses(List<TagEntity> tags, List<Verse> verses) {
    if (verses != null &&
        verses.isNotEmpty &&
        tags != null &&
        tags.isNotEmpty) {
      final Map<int, TagEntity> tagsMap =
          Map.fromIterable(tags, key: (tag) => tag.id, value: (tag) => tag);
      final isAnySelected = tagsMap.values.any((tag) => tag.included == true);// ||
          //tagsMap.values.every((tag) => tag.included == false);
      return verses
              .where((verse) =>
                  (!isAnySelected || _isIncluded(verse, tagsMap)) &&
                  !_isExcluded(verse, tagsMap))
              .map(
                  (verse) => verse.copyWith(tags: _tagsOfVerse(verse, tagsMap)))
              .toList() ??
          [];
    } else {
      return verses;
    }
  }

  bool _isIncluded(Verse verse, Map<int, TagEntity> tagsMap) {
    return verse.tags.keys.any((id) => tagsMap[id]?.included == true);
  }

  bool _isExcluded(Verse verse, Map<int, TagEntity> tagsMap) {
    return verse.tags.keys.any((id) => tagsMap[id]?.included == false);
  }

  Map<int, String> _tagsOfVerse(Verse verse, Map<int, TagEntity> tagsMap) {
    final entries = verse.tags?.entries
        ?.where((entry) => tagsMap[entry.key] != null)
        ?.map((entry) =>
            MapEntry<int, String>(entry.key, tagsMap[entry.key].text));
    return Map.fromEntries(entries ?? {});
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
    return super.close();
  }
}
