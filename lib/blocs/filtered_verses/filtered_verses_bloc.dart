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
    final state = this.state;
    final tagged = versesBloc.state;
    if (state is FilteredVersesSuccess && tagged is TaggedVersesSuccess) {
      yield await compute(_filteredVersesLoadSuccess, (
        tagged: tagged,
        queryFilter: QueryFilter(event.query),
        reviewedTodayFilter: state.reviewedTodayFilter
      ));
    }
  }

  Stream<FilteredVersesState> _mapReviewedTodayFilterUpdatedToState(
    ReviewedTodayFilterUpdated event,
  ) async* {
    final state = this.state;
    final tagged = versesBloc.state;
    if (state is FilteredVersesSuccess && tagged is TaggedVersesSuccess) {
      yield await compute(_filteredVersesLoadSuccess, (
        tagged: tagged,
        queryFilter: state.queryFilter,
        reviewedTodayFilter: ReviewedTodayFilter(event.value)
      ));
    }
  }

  Stream<FilteredVersesState> _mapVersesLoadedToState(
      TaggedVersesLoaded event) async* {
    final state = this.state;
    final tagged = versesBloc.state;
    if (tagged is TaggedVersesSuccess) {
      _log.fine('$runtimeType._mapVersesLoadedToState started');
      final resultState = await compute(_filteredVersesLoadSuccess, (
        tagged: tagged,
        queryFilter: state is FilteredVersesSuccess
            ? state.queryFilter
            : const QueryFilter(),
        reviewedTodayFilter: state is FilteredVersesSuccess
            ? state.reviewedTodayFilter
            : const ReviewedTodayFilter()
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
      ({
        TaggedVersesSuccess tagged,
        QueryFilter queryFilter,
        ReviewedTodayFilter reviewedTodayFilter
      }) args) {
    var verses = _applyFilter(args.tagged.verses, args.queryFilter);
    if (args.queryFilter.query.isEmpty) {
      verses = _applyTags(verses, args.tagged.tags, args.reviewedTodayFilter);
    }
    return FilteredVersesSuccess(
      verses,
      date: DateService().today,
      queryFilter: args.queryFilter,
      reviewedTodayFilter: args.reviewedTodayFilter,
    );
  }

  static List<Verse> _applyFilter(
      List<Verse> verses, VisibilityFilter? filter) {
    return verses.where((verse) {
      return filter == null || filter.appliesTo(verse);
    }).toList();
  }

  static List<Verse> _applyTags(
      List<Verse> verses, List<Tag> tags, ReviewedTodayFilter filter) {
    final isAnySelected = _isAnySelected(tags, filter.reviewedToday);
    final Map<int, Tag> tagsMap = {for (var tag in tags) tag.id: tag};
    return verses
        .where((verse) =>
            (!isAnySelected || _isIncluded(verse, tagsMap, filter)) &&
            !_isExcluded(verse, tagsMap, filter))
        .toList();
  }

  static bool _isAnySelected(List<Tag> tags, bool? reviewedToday) {
    return reviewedToday != null && reviewedToday ||
        tags.any((tag) => tag.included == true);
  }

  static bool _isIncluded(
      Verse verse, Map<int, Tag> tagsMap, ReviewedTodayFilter filter) {
    return verse.tags.keys.any((id) => tagsMap[id]?.included == true) ||
        filter.reviewedToday == true && filter.appliesTo(verse);
  }

  static bool _isExcluded(
      Verse verse, Map<int, Tag> tagsMap, ReviewedTodayFilter filter) {
    return verse.tags.keys.any((id) => tagsMap[id]?.included == false) ||
        filter.reviewedToday == false && filter.appliesTo(verse);
  }

  @override
  Future<void> close() {
    versesSubscription.cancel();
    homeWidgetSubscription.cancel();
    return super.close();
  }
}
