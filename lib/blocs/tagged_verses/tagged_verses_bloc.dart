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
      add(TagsUpdated(state.entities));
    }
  }

  void _versesBlocUpdated(EntitiesState<Verse> state) {
    if (state is EntitiesLoadSuccess<Verse>) {
      add(VersesUpdated(state.entities));
    } else if(state is EntitiesLoadInProgress) {
      add(TaggedVersesReloaded());
    }
  }

  @override
  Stream<TaggedVersesState> mapEventToState(TaggedVersesEvent event) async* {
    if (event is VersesUpdated) {
      yield* _mapVersesUpdatedToState(event);
    } else if (event is TagsUpdated) {
      yield* _mapTagsUpdatedToState(event);
    } else if (event is TaggedVersesReloaded) {
      yield* _mapTaggedVersesReloadedToState();
    }
  }

  Stream<TaggedVersesState> _mapTaggedVersesReloadedToState() async* {
    yield TaggedVersesLoadInProgress();
  }

  Stream<TaggedVersesState> _mapVersesUpdatedToState(
    VersesUpdated event,
  ) async* {
    if (tagsBloc.state is EntitiesLoadSuccess<TagEntity>) {
      yield _taggedVersesLoadSuccess(
          (tagsBloc.state as EntitiesLoadSuccess<TagEntity>).entities,
          event.verses);
    }
  }

  Stream<TaggedVersesState> _mapTagsUpdatedToState(
    TagsUpdated event,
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
      final isAnySelected = tagsMap.values.any((tag) => tag.included == true) ||
          tagsMap.values.every((tag) => tag.included == false);
      return verses
              .where((verse) =>
                  (!isAnySelected ||
                      verse.tags.keys
                          .any((id) => tagsMap[id].included == true)) &&
                  verse.tags.keys.every((id) => tagsMap[id].included != false))
              .map((verse) => verse.copyWith(
                    tags: verse.tags?.map((key, value) =>
                            MapEntry<int, String>(key, tagsMap[key].text)) ??
                        {},
                  ))
              .toList() ??
          [];
    } else {
      return verses;
    }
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
