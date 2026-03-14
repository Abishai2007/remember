import 'dart:async';
import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logging/logging.dart';
import 'package:remem_me/config/anr_prevention_config.dart';
import 'package:remem_me/models/models.dart';
import 'package:rxdart/rxdart.dart';

import '../../services/home_widget_service.dart';
import '../blocs.dart';

class FilteredVersesBloc
    extends Bloc<FilteredVersesEvent, FilteredVersesState> {
  static final _log = Logger('FilteredVersesBloc');
  late TaggedVersesBloc _versesBloc;
  late StreamSubscription _versesSubscription;
  late StreamSubscription _todaySubscription;
  late StreamSubscription _homeWidgetSubscription;

  FilteredVersesBloc() : super(_initialState()) {
    _versesBloc = I<TaggedVersesBloc>();
    on<FilteredVersesEvent>(
        (event, emit) => emit.forEach(mapEventToState(event),
            onData: (FilteredVersesState result) => result),
        transformer: sequential());
    _versesSubscription = _versesBloc.stream
        .startWith(_versesBloc.state)
        .listen(_versesBlocUpdated);
    _todaySubscription =
        I<DateService>().todayStream.skip(1).listen((today) async {
      add(DateChanged(today));
    });
    if (!kIsWeb) {
      _setupHomeWidgetUpdates();
    }
  }

  void _setupHomeWidgetUpdates() {
    _homeWidgetSubscription = stream
        .distinct((prev, next) =>
            next is! FilteredVersesSuccess ||
            prev is FilteredVersesSuccess &&
                listEquals(prev.filteredVerses, next.filteredVerses) &&
                prev.reviewedTodayFilter.date == next.reviewedTodayFilter.date)
        .listen((state) {
      if (state is FilteredVersesSuccess &&
          !kIsWeb &&
          (Platform.isAndroid ||
              (Platform.isIOS && AnrPreventionConfig.enableIosHomeWidgets))) {
        I<HomeWidgetService>().update(state.filteredVerses);
      }
    });
  }

  static FilteredVersesState _initialState() {
    final versesBloc = I<TaggedVersesBloc>();
    if (versesBloc.state is TaggedVersesSuccess) {
      return FilteredVersesSuccess(
        (versesBloc.state as TaggedVersesSuccess).verses,
        reviewedTodayFilter: ReviewedTodayFilter(I<DateService>().today),
      );
    } else if (versesBloc.state is TaggedVersesInProgress) {
      return FilterInProgress();
    }
    return InitialFilterVersesState();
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
    if (event is FilterUpdated) {
      yield* _mapFilterUpdatedToState(event);
    } else if (event is TaggedVersesLoaded) {
      yield* _mapVersesLoadedToState(event);
    } else if (event is TaggedVersesUpdated) {
      yield* _mapVersesUpdatedToState();
    } else if (event is FilteredVersesReloaded) {
      yield* _mapFilteredVersesReloadedToState();
    } else if (event is DateChanged) {
      yield* _mapDateChangedToState(event);
    } else if (event is FiltersReset) {
      yield* _mapFiltersResetToState();
    } else if (event is TaggingFailed) {
      yield FilterFailure();
    }
  }

  Stream<FilteredVersesState> _mapFilterUpdatedToState(
      FilterUpdated event) async* {
    final state = this.state;
    final tagged = _versesBloc.state;
    if (state is FilteredVersesSuccess && tagged is TaggedVersesSuccess) {
      yield await compute(_filteredVersesLoadSuccess, (
        tagged: tagged,
        queryFilter: event is SearchFilterUpdated
            ? QueryFilter(event.query)
            : state.queryFilter,
        reviewedTodayFilter: event is ReviewedTodayFilterUpdated
            ? ReviewedTodayFilter(I<DateService>().today, event.value)
            : state.reviewedTodayFilter,
        sharedFilter: event is SharedFilterUpdated
            ? SharedFilter(event.value)
            : state.sharedFilter,
      ));
    }
  }

  Stream<FilteredVersesState> _mapFilteredVersesReloadedToState() async* {
    final state = this.state;
    yield state is FilteredVersesSuccess
        ? state.copyWith(isUpdating: true)
        : FilterInProgress();
  }

  Stream<FilteredVersesState> _mapVersesLoadedToState(
      TaggedVersesLoaded event) async* {
    final state = this.state;
    final tagged = _versesBloc.state;
    if (tagged is TaggedVersesSuccess) {
      _log.fine('$runtimeType._mapVersesLoadedToState started');
      final resultState = await compute(_filteredVersesLoadSuccess, (
        tagged: tagged,
        queryFilter: state is FilteredVersesSuccess
            ? state.queryFilter
            : const QueryFilter(),
        reviewedTodayFilter: state is FilteredVersesSuccess
            ? state.reviewedTodayFilter
            : ReviewedTodayFilter(I<DateService>().today),
        sharedFilter: state is FilteredVersesSuccess
            ? state.sharedFilter
            : const SharedFilter(),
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

  Stream<FilteredVersesState> _mapFiltersResetToState() async* {
    final tagged = _versesBloc.state;
    if (tagged is TaggedVersesSuccess) {
      yield await compute(_filteredVersesLoadSuccess, (
        tagged: tagged,
        queryFilter: const QueryFilter(),
        reviewedTodayFilter: ReviewedTodayFilter(I<DateService>().today),
        sharedFilter: const SharedFilter(),
      ));
    }
  }

  Stream<FilteredVersesState> _mapDateChangedToState(DateChanged event) async* {
    final state = this.state;
    final tagged = _versesBloc.state;
    if (state is FilteredVersesSuccess && tagged is TaggedVersesSuccess) {
      // Signal that update is in progress before processing
      yield state.copyWith(isUpdating: true);
      final result = await compute(_filteredVersesLoadSuccess, (
        tagged: tagged,
        queryFilter: state.queryFilter,
        reviewedTodayFilter: ReviewedTodayFilter(event.today, null),
        sharedFilter: state.sharedFilter,
      ));
      yield result;
    }
  }

  static FilteredVersesSuccess _filteredVersesLoadSuccess(
      ({
        TaggedVersesSuccess tagged,
        QueryFilter queryFilter,
        ReviewedTodayFilter reviewedTodayFilter,
        SharedFilter sharedFilter,
      }) args) {
    // Adjust filters based on available data
    final reviewedTodayFilter = _adjustReviewedTodayFilter(
        args.tagged.verses, args.reviewedTodayFilter);
    final sharedFilter =
        _adjustSharedFilter(args.tagged.verses, args.sharedFilter);

    // Apply filters
    var verses = args.tagged.verses
        .where((verse) => args.queryFilter.appliesTo(verse))
        .toList();

    if (args.queryFilter.query.isEmpty) {
      verses = _applyFilters(
          verses, args.tagged.tags, reviewedTodayFilter, sharedFilter);
    }

    return FilteredVersesSuccess(
      verses,
      queryFilter: args.queryFilter,
      reviewedTodayFilter: reviewedTodayFilter,
      sharedFilter: sharedFilter,
    );
  }

  static ReviewedTodayFilter _adjustReviewedTodayFilter(
      List<Verse> verses, ReviewedTodayFilter filter) {
    return verses.any((verse) => verse.review == filter.date) // Use passed today parameter
        ? filter
        : ReviewedTodayFilter(filter.date, null);
  }

  static SharedFilter _adjustSharedFilter(
      List<Verse> verses, SharedFilter filter) {
    return verses.any((verse) => verse.shared != null)
        ? filter
        : const SharedFilter(null);
  }

  static List<Verse> _applyFilters(List<Verse> verses, List<Tag> tags,
      ReviewedTodayFilter todayFilter, SharedFilter sharedFilter) {
    final isAnySelected = _isAnyFilterActive(
        tags, todayFilter.reviewedToday, sharedFilter.shared);
    final tagsMap = {for (var tag in tags) tag.id: tag};

    return verses.where((verse) {
      if (isAnySelected &&
          !_hasActiveInclusionFilter(
              verse, tagsMap, todayFilter, sharedFilter)) {
        return false;
      }
      return !_isExcludedByAnyFilter(verse, tagsMap, todayFilter, sharedFilter);
    }).toList();
  }

  static bool _isAnyFilterActive(
      List<Tag> tags, bool? reviewedToday, bool? shared) {
    return reviewedToday == true ||
        shared == true ||
        tags.any((tag) => tag.included == true);
  }

  static bool _hasActiveInclusionFilter(Verse verse, Map<int, Tag> tagsMap,
      ReviewedTodayFilter todayFilter, SharedFilter sharedFilter) {
    return verse.tags.keys.any((id) => tagsMap[id]?.included == true) ||
        todayFilter.isIncluded(verse) ||
        sharedFilter.isIncluded(verse);
  }

  static bool _isExcludedByAnyFilter(Verse verse, Map<int, Tag> tagsMap,
      ReviewedTodayFilter todayFilter, SharedFilter sharedFilter) {
    return verse.tags.keys.any((id) => tagsMap[id]?.included == false) ||
        todayFilter.isExcluded(verse) ||
        sharedFilter.isExcluded(verse);
  }

  @override
  Future<void> close() {
    _versesSubscription.cancel();
    _todaySubscription.cancel();
    _homeWidgetSubscription.cancel();
    return super.close();
  }
}
