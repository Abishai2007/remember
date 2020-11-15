import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:remem_me/blocs/entities/entities.dart';
import 'package:remem_me/blocs/filtered_verses/filtered_verses.dart';
import 'package:remem_me/blocs/verses/verses.dart';
import 'package:remem_me/models/models.dart';
import 'package:repository_core/repository_core.dart';

import '../blocs.dart';

// todo: move business logic to service
class FilteredVersesBloc
    extends Bloc<FilteredVersesEvent, FilteredVersesState> {
  final VersesBloc versesBloc;
  final TagsBloc tagsBloc;
  StreamSubscription versesSubscription;
  StreamSubscription tagsSubscription;

  FilteredVersesBloc({@required this.versesBloc, @required this.tagsBloc})
      : super(
          versesBloc.state is EntitiesLoadSuccess<Verse> &&
                  tagsBloc.state is EntitiesLoadSuccess<Tag>
              ? FilteredVersesLoadSuccess(
                  filteredVerses:
                      (versesBloc.state as EntitiesLoadSuccess<Verse>).entities,
                  activeFilter: VisibilityFilter(),
                )
              : FilteredVersesLoadInProgress(),
        ) {
    versesSubscription = versesBloc.listen((state) {
      if (state is EntitiesLoadSuccess<Verse>) {
        add(VersesUpdated(state.entities));
      }
    });
    tagsSubscription = tagsBloc.listen((state) {
      if (state is EntitiesLoadSuccess<Tag>) {
        add(TagsUpdated(state.entities));
      }
    });
  }

  @override
  Stream<FilteredVersesState> mapEventToState(
      FilteredVersesEvent event) async* {
    if (event is FilterUpdated) {
      yield* _mapFilterUpdatedToState(event);
    } else if (event is VersesUpdated) {
      yield* _mapVersesUpdatedToState(event);
    } else if (event is TagsUpdated) {
      yield* _mapTagsUpdatedToState(event);
    }
  }

  Stream<FilteredVersesState> _mapFilterUpdatedToState(
    FilterUpdated event,
  ) async* {
    if (versesBloc.state is EntitiesLoadSuccess<Verse> &&
        tagsBloc.state is EntitiesLoadSuccess) {
      final visibilityFilter = event.filter;
      yield _filteredVersesLoadSuccess(visibilityFilter);
    }
  }

  Stream<FilteredVersesState> _mapVersesUpdatedToState(
    VersesUpdated event,
  ) async* {
    final visibilityFilter = state is FilteredVersesLoadSuccess
        ? (state as FilteredVersesLoadSuccess).activeFilter
        : VisibilityFilter();
    if (versesBloc.state is EntitiesLoadSuccess<Verse> &&
        tagsBloc.state is EntitiesLoadSuccess<Tag>) {
      yield _filteredVersesLoadSuccess(visibilityFilter);
    }
  }

  Stream<FilteredVersesState> _mapTagsUpdatedToState(
    TagsUpdated event,
  ) async* {
    if (versesBloc.state is EntitiesLoadSuccess<Verse>) {
      final visibilityFilter = state is FilteredVersesLoadSuccess
          ? (state as FilteredVersesLoadSuccess).activeFilter
          : VisibilityFilter();
      yield _filteredVersesLoadSuccess(visibilityFilter);
    }
  }

  FilteredVersesLoadSuccess _filteredVersesLoadSuccess(
      VisibilityFilter visibilityFilter) {
    var verses = _mapVersesToFilteredVerses(
      (versesBloc.state as EntitiesLoadSuccess<Verse>).entities,
      visibilityFilter,
    );
    verses = _mapTagsToVerses(
        verses, (tagsBloc.state as EntitiesLoadSuccess).entities);
    return FilteredVersesLoadSuccess(
      filteredVerses: verses,
      activeFilter: visibilityFilter,
    );
  }

  List<Verse> _mapVersesToFilteredVerses(
      List<Verse> verses, VisibilityFilter filter) {
    return verses.where((verse) {
      return filter.query == null ||
          filter.query.isEmpty ||
          verse.reference
              .toLowerCase()
              .startsWith(filter.query.toLowerCase()) ||
          verse.passage.toLowerCase().contains(filter.query.toLowerCase());
    }).toList();
  }

  List<Verse> _mapTagsToVerses(List<Verse> verses, List<Tag> tags) {
    if (verses != null &&
        verses.isNotEmpty &&
        tags != null &&
        tags.isNotEmpty) {
      final Map<int, String> tagsMap = Map.fromIterable(tags,
          key: (tag) => tag.id, value: (tag) => tag.text);
      return verses
              .map((verse) => verse.copyWith(
                    tags: verse.tags?.map((key, value) =>
                            MapEntry<int, String>(key, tagsMap[key])) ??
                        {},
                  ))
              .toList() ??
          [];
    } else {
      return verses;
    }
  }

  @override
  Future<void> close() {
    versesSubscription.cancel();
    tagsSubscription.cancel();
    return super.close();
  }
}
