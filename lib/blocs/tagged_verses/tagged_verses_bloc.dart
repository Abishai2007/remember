import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';
import 'package:remem_me/models/models.dart';
import 'package:repository/repository.dart';
import 'package:rxdart/rxdart.dart';

import '../blocs.dart';

class TaggedVersesBloc extends Bloc<TaggedVersesEvent, TaggedVersesState> {
  static final _log = Logger('TaggedVersesBloc');
  late VersesBloc versesBloc;
  late TagsBloc tagsBloc;
  late StreamSubscription versesSubscription;
  late StreamSubscription tagsSubscription;

  TaggedVersesBloc() : super(InitialTaggedVersesState()) {
    versesBloc = I<VersesBloc>();
    tagsBloc = I<TagsBloc>();
    on<TaggedVersesEvent>(
        (event, emit) => emit.forEach(mapEventToState(event),
            onData: (TaggedVersesState result) => result),
        transformer: sequential()); // process events sequentially
    versesSubscription = versesBloc.stream
        .startWith(versesBloc.state)
        .listen(_versesBlocUpdated);
    tagsSubscription =
        tagsBloc.stream.startWith(tagsBloc.state).listen(_tagsBlocUpdated);
  }

  void _tagsBlocUpdated(EntitiesState<TagEntity>? state) {
    if (state is EntitiesLoadSuccess<TagEntity>) {
      if (state.isUpdating) {
        add(TagsUpdated());
      } else {
        add(TagsLoaded(state.items));
      }
    } else if (state is EntitiesLoadFailure<TagEntity>) {
      add(const TagsLoaded([])); // fail silently
    }
  }

  void _versesBlocUpdated(EntitiesState<VerseEntity>? state) {
    if (state is EntitiesLoadSuccess<Verse>) {
      if (state.isUpdating) {
        add(VersesUpdated());
      } else {
        add(VersesLoaded(state.items));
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
      yield TaggedVersesInProgress();
      _log.fine(
          '$runtimeType._mapVersesLoadedToState for ${event.runtimeType}');
      final resultState = await _taggedVersesLoadSuccess(
          (tagsBloc.state as EntitiesLoadSuccess<TagEntity>).items,
          event.verses);
      _log.fine('$runtimeType._mapVersesLoadedToState ended');
      yield resultState;
    } else if (tagsBloc.state is EntitiesLoadFailure<TagEntity>) {
      yield TaggedVersesInProgress();
      yield await _taggedVersesLoadSuccess([], event.verses); // fail silently
    }
  }

  Stream<TaggedVersesState> _mapTagsLoadedToState(
    TagsLoaded event,
  ) async* {
    if (versesBloc.state is EntitiesLoadSuccess<Verse>) {
      final currentState = state;
      if (currentState is TaggedVersesSuccess) {
        // Already showing - update in place (preserves UI, scroll position)
        yield await _taggedVersesLoadSuccess(event.tags, currentState.verses);
      } else {
        // Initial load - show progress
        yield TaggedVersesInProgress();
        yield await _taggedVersesLoadSuccess(
            event.tags, (versesBloc.state as EntitiesLoadSuccess<Verse>).items);
      }
    }
  }

  Future<TaggedVersesSuccess> _taggedVersesLoadSuccess(
      List<TagEntity> tags, List<Verse> verses) async {
    // Optimize tag resolution for large datasets using compute()
    final optimizedResult = await _computeTaggedVerses(tags, verses);
    final nonEmptyTags = optimizedResult.nonEmptyTags;
    final taggedVerses = optimizedResult.taggedVerses;
    return TaggedVersesSuccess(verses: taggedVerses, tags: nonEmptyTags);
  }

  /// Process tag-verse mapping in compute isolate for better performance
  Future<TaggedVersesResult> _computeTaggedVerses(List<TagEntity> tags, List<Verse> verses) async {
    if (verses.isEmpty || tags.isEmpty) {
      return TaggedVersesResult(verses, []);
    }
    
    // Use compute() for CPU-intensive tag resolution on large datasets
    if (verses.length > 100 || tags.length > 50) {
      return await compute(_processTaggedVersesInIsolate, 
          TaggedVersesInput(tags, verses));
    } else {
      // For small datasets, process on main thread to avoid isolate overhead
      return _processTaggedVersesSync(tags, verses);
    }
  }

  /// Synchronous tag processing for small datasets
  TaggedVersesResult _processTaggedVersesSync(List<TagEntity> tags, List<Verse> verses) {
    // Pre-compute tag map for O(1) lookups instead of O(n) searches
    final tagsMap = <int, TagEntity>{for (var tag in tags) tag.id: tag};
    
    // Process verses with optimized tag resolution
    final taggedVerses = verses.map((verse) => 
        verse.copyWith(tags: _optimizedTagsOfVerse(verse, tagsMap))).toList();
    
    // Calculate tag sizes efficiently
    final nonEmptyTags = _calculateNonEmptyTags(verses, tags);
    
    return TaggedVersesResult(taggedVerses, nonEmptyTags);
  }

  /// Optimized tag resolution with O(1) lookups
  Map<int, String?> _optimizedTagsOfVerse(Verse verse, Map<int, TagEntity> tagsMap) {
    final result = <int, String?>{};
    
    // Direct map lookup instead of linear search
    for (final entry in verse.tags.entries) {
      final tag = tagsMap[entry.key];
      if (tag != null) {
        result[entry.key] = tag.text;
      }
    }
    
    return result;
  }

  /// Calculate non-empty tags more efficiently
  List<Tag> _calculateNonEmptyTags(List<Verse> verses, List<TagEntity> tags) {
    // Count verse usage per tag efficiently
    final tagCounts = <int, int>{};
    
    for (final verse in verses) {
      for (final tagId in verse.tags.keys) {
        tagCounts[tagId] = (tagCounts[tagId] ?? 0) + 1;
      }
    }
    
    // Create Tag objects only for non-empty tags
    return tags
        .where((tag) => (tagCounts[tag.id] ?? 0) > 0)
        .map((tag) => Tag.fromEntity(tag, size: tagCounts[tag.id] ?? 0))
        .toList();
  }


  @override
  Future<void> close() {
    versesSubscription.cancel();
    tagsSubscription.cancel();
    return super.close();
  }
}

/// Input data for compute() tag processing
class TaggedVersesInput {
  final List<TagEntity> tags;
  final List<Verse> verses;
  
  const TaggedVersesInput(this.tags, this.verses);
}

/// Result data from compute() tag processing
class TaggedVersesResult {
  final List<Verse> taggedVerses;
  final List<Tag> nonEmptyTags;
  
  const TaggedVersesResult(this.taggedVerses, this.nonEmptyTags);
}

/// Static function for compute() isolate tag processing
/// Must be static/top-level to work with compute()
TaggedVersesResult _processTaggedVersesInIsolate(TaggedVersesInput input) {
  final tags = input.tags;
  final verses = input.verses;
  
  // Pre-compute tag map for O(1) lookups instead of O(n) searches
  final tagsMap = <int, TagEntity>{for (var tag in tags) tag.id: tag};
  
  // Process verses with optimized tag resolution
  final taggedVerses = verses.map((verse) {
    final result = <int, String?>{};
    
    // Direct map lookup instead of linear search
    for (final entry in verse.tags.entries) {
      final tag = tagsMap[entry.key];
      if (tag != null) {
        result[entry.key] = tag.text;
      }
    }
    
    return verse.copyWith(tags: result);
  }).toList();
  
  // Calculate tag sizes efficiently
  final tagCounts = <int, int>{};
  for (final verse in verses) {
    for (final tagId in verse.tags.keys) {
      tagCounts[tagId] = (tagCounts[tagId] ?? 0) + 1;
    }
  }
  
  // Create Tag objects only for non-empty tags
  final nonEmptyTags = tags
      .where((tag) => (tagCounts[tag.id] ?? 0) > 0)
      .map((tag) => Tag.fromEntity(tag, size: tagCounts[tag.id] ?? 0))
      .toList();
  
  return TaggedVersesResult(taggedVerses, nonEmptyTags);
}
