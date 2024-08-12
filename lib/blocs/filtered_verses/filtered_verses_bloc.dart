import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logging/logging.dart';
import 'package:remem_me/models/models.dart';
import 'package:rxdart/rxdart.dart';
import 'package:time_machine/time_machine.dart';

import '../../services/home_widget_service.dart';
import '../blocs.dart';

class FilteredVersesBloc
    extends Bloc<FilteredVersesEvent, FilteredVersesState> {
  static final _log = Logger('FilteredVersesBloc');
  late TaggedVersesBloc versesBloc;
  late StreamSubscription versesSubscription;
  late StreamSubscription homeWidgetSubscription;

  FilteredVersesBloc() : super(_initialState()) {
    versesBloc = di<TaggedVersesBloc>();
    on<FilteredVersesEvent>(
        (event, emit) => emit.forEach(mapEventToState(event),
            onData: (FilteredVersesState result) => result),
        transformer: sequential()); // process events sequentially
    versesSubscription = versesBloc.stream
        .startWith(versesBloc.state)
        .listen(_versesBlocUpdated);
    homeWidgetSubscription = stream
        .distinct((prev, next) =>
            kIsWeb ||
            next is! FilteredVersesSuccess ||
            prev is FilteredVersesSuccess &&
                listEquals(prev.filteredVerses, next.filteredVerses) &&
                prev.date == next.date)
        .debounceTime(const Duration(seconds: 2))
        .listen((state) {
      if (state is FilteredVersesSuccess) {
        di<HomeWidgetService>().update(state.filteredVerses);
      }
    });
  }

  static FilteredVersesState _initialState() {
    final versesBloc = di<TaggedVersesBloc>();
    switch (versesBloc.state.runtimeType) {
      case TaggedVersesSuccess:
        return FilteredVersesSuccess(
          (versesBloc.state as TaggedVersesSuccess).verses,
          date: DateService().today,
        );
      case TaggedVersesInProgress:
        return FilterInProgress();
      case InitialTaggedVersesState:
      default:
        return InitialFilterVersesState();
    }
  }

  void _versesBlocUpdated(TaggedVersesState? state) {
    if (state is TaggedVersesSuccess) {
      if (state.isUpdating) {
        add(TaggedVersesUpdated());
      } else {
        add(TaggedVersesLoaded(state.verses));
      }
    } else if (state is TaggedVersesInProgress) {
      add(FilteredVersesReloaded());
    } else if (state is TaggedVersesFailure) {
      add(TaggingFailed());
    }
  }

  Stream<FilteredVersesState> mapEventToState(
      FilteredVersesEvent event) async* {
    if (event is SearchFilterUpdated) {
      yield* _mapSearchFilterUpdatedToState(event);
    } else if (event is ReviewedTodayFilterUpdated) {
      yield* _mapReviewedTodayFilterUpdatedToState(event);
    } else if (event is TaggedVersesLoaded) {
      yield* _mapVersesLoadedToState(event);
    } else if (event is TaggedVersesUpdated) {
      yield* _mapVersesUpdatedToState();
    } else if (event is FilteredVersesReloaded) {
      yield* _mapFilteredVersesReloadedToState();
    } else if (event is AppResumed) {
      yield* _mapAppResumedToState();
    } else if (event is TaggingFailed) {
      yield FilterFailure();
    }
  }

  Stream<FilteredVersesState> _mapFilteredVersesReloadedToState() async* {
    final state = this.state;
    yield state is FilteredVersesSuccess
        ? state.copyWith(isUpdating: true)
        : FilterInProgress();
  }

  Stream<FilteredVersesState> _mapSearchFilterUpdatedToState(
    SearchFilterUpdated event,
  ) async* {
    if (state is FilteredVersesSuccess) {
      yield await compute(_filteredVersesLoadSuccess, (
        tagged: versesBloc.state as TaggedVersesSuccess,
        visibilityFilter: QueryFilter(event.query)
      ));
    }
  }

  Stream<FilteredVersesState> _mapReviewedTodayFilterUpdatedToState(
    ReviewedTodayFilterUpdated event,
  ) async* {
    if (state is FilteredVersesSuccess) {
      final prevFilter = (state as FilteredVersesSuccess).queryFilter!;
      final visibilityFilter = event.value == null
          ? prevFilter.copyWith(nullValues: ['reviewedToday'])
          : prevFilter.copyWith(reviewedToday: event.value);
      yield await compute(_filteredVersesLoadSuccess, (
        tagged: versesBloc.state as TaggedVersesSuccess,
        visibilityFilter: visibilityFilter
      ));
    }
  }

  Stream<FilteredVersesState> _mapVersesLoadedToState(
    TaggedVersesLoaded event,
  ) async* {
    final visibilityFilter = state is FilteredVersesSuccess
        ? (state as FilteredVersesSuccess).queryFilter
        : const VisibilityFilter();
    if (versesBloc.state is TaggedVersesSuccess) {
      _log.fine('$runtimeType._mapVersesLoadedToState started');
      final resultState = await compute(_filteredVersesLoadSuccess, (
        tagged: versesBloc.state as TaggedVersesSuccess,
        visibilityFilter: visibilityFilter
      ));
      _log.fine('$runtimeType._mapVersesLoadedToState ended');
      yield resultState;
    }
  }

  Stream<FilteredVersesState> _mapVersesUpdatedToState() async* {
    final state = this.state;
    if (state is FilteredVersesSuccess) {
      yield state.copyWith(isUpdating: true);
    }
  }

  Stream<FilteredVersesState> _mapAppResumedToState() async* {
    final state = this.state;
    final LocalDate today = DateService().today;
    if (state is FilteredVersesSuccess && state.date != today) {
      yield state.copyWith(date: today);
    }
  }

  static FilteredVersesSuccess _filteredVersesLoadSuccess(
      ({TaggedVersesSuccess tagged, QueryFilter queryFilter, ReviewedTodayFilter reviewedTodayFilter}) args) {
    final isAnySelected = _isAnySelected(args.tagged.tags, args.reviewedTodayFilter.reviewedToday);
    var verses = _applyFilter(args.tagged.verses, args.visibilityFilter);
    if (args.visibilityFilter?.query == null ||
        args.visibilityFilter!.query.isEmpty) {
      verses = _applyTags(verses, args.tagged.tags, isAnySelected);
    }
    return FilteredVersesSuccess(
      verses,
      date: DateService().today,
      queryFilter: args.visibilityFilter,
    );
  }

  static List<Verse> _applyFilter(
      List<Verse> verses, VisibilityFilter? filter, bool isAnySelected) {
    return verses.where((verse) {
      return filter == null || filter.appliesTo(verse);
    }).toList();
  }

  static List<Verse> _applyTags(List<Verse> verses, List<Tag> tags, bool isAnySelected) {
    final Map<int, Tag> tagsMap = {for (var tag in tags) tag.id: tag};
    return verses
        .where((verse) =>
            (!isAnySelected || _isIncluded(verse, tagsMap)) &&
            !_isExcluded(verse, tagsMap))
        .toList();
  }

  static bool _isAnySelected(List<Tag> tags, bool? reviewedToday) {
    reviewedToday != null && reviewedToday ||
        tags.any((tag) => tag.included == true);
  }

  static bool _isIncluded(Verse verse, Map<int, Tag> tagsMap) {
    return verse.tags.keys.any((id) => tagsMap[id]?.included == true);
  }

  static bool _isExcluded(Verse verse, Map<int, Tag> tagsMap) {
    return verse.tags.keys.any((id) => tagsMap[id]?.included == false);
  }

  @override
  Future<void> close() {
    versesSubscription.cancel();
    homeWidgetSubscription.cancel();
    return super.close();
  }
}
