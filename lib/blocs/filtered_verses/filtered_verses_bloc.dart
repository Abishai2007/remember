import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logging/logging.dart';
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
        transformer: sequential()); // process events sequentially
    _versesSubscription = _versesBloc.stream
        .startWith(_versesBloc.state)
        .listen(_versesBlocUpdated);
    _todaySubscription =
        DateService().todayStream.skip(1).listen((today) async {
      add(DateChanged(today));
    });
    if (!kIsWeb) {
      _homeWidgetSubscription = stream
          .distinct((prev, next) =>
              kIsWeb ||
              next is! FilteredVersesSuccess ||
              prev is FilteredVersesSuccess &&
                  listEquals(prev.filteredVerses, next.filteredVerses) &&
                  prev.date == next.date)
          .debounceTime(const Duration(seconds: 2))
          .listen((state) {
        if (state is FilteredVersesSuccess) {
          I<HomeWidgetService>().update(state.filteredVerses);
        }
      });
    }
  }

  static FilteredVersesState _initialState() {
    final versesBloc = I<TaggedVersesBloc>();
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
    } else if (event is SharedFilterUpdated) {
      yield* _mapSharedFilterUpdatedToState(event);
    } else if (event is TaggedVersesLoaded) {
      yield* _mapVersesLoadedToState(event);
    } else if (event is TaggedVersesUpdated) {
      yield* _mapVersesUpdatedToState();
    } else if (event is FilteredVersesReloaded) {
      yield* _mapFilteredVersesReloadedToState();
    } else if (event is DateChanged) {
      yield* _mapDateChangedToState(event);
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
    final tagged = _versesBloc.state;
    if (state is FilteredVersesSuccess && tagged is TaggedVersesSuccess) {
      yield await compute(_filteredVersesLoadSuccess, (
        tagged: tagged,
        queryFilter: QueryFilter(event.query),
        reviewedTodayFilter: state.reviewedTodayFilter,
        sharedFilter: state.sharedFilter,
      ));
    }
  }

  Stream<FilteredVersesState> _mapReviewedTodayFilterUpdatedToState(
    ReviewedTodayFilterUpdated event,
  ) async* {
    final state = this.state;
    final tagged = _versesBloc.state;
    if (state is FilteredVersesSuccess && tagged is TaggedVersesSuccess) {
      yield await compute(_filteredVersesLoadSuccess, (
        tagged: tagged,
        queryFilter: state.queryFilter,
        reviewedTodayFilter: ReviewedTodayFilter(event.value),
        sharedFilter: state.sharedFilter,
      ));
    }
  }

  Stream<FilteredVersesState> _mapSharedFilterUpdatedToState(
    SharedFilterUpdated event,
  ) async* {
    final state = this.state;
    final tagged = _versesBloc.state;
    if (state is FilteredVersesSuccess && tagged is TaggedVersesSuccess) {
      yield await compute(_filteredVersesLoadSuccess, (
        tagged: tagged,
        queryFilter: state.queryFilter,
        reviewedTodayFilter: state.reviewedTodayFilter,
        sharedFilter: SharedFilter(event.value),
      ));
    }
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
            : const ReviewedTodayFilter(),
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

  Stream<FilteredVersesState> _mapDateChangedToState(DateChanged event) async* {
    final state = this.state;
    final tagged = _versesBloc.state;
    if (state is FilteredVersesSuccess && tagged is TaggedVersesSuccess) {
      yield await compute(_filteredVersesLoadSuccess, (
        tagged: tagged,
        queryFilter: state.queryFilter,
        reviewedTodayFilter: ReviewedTodayFilter(null),
      sharedFilter: state.sharedFilter,
      ));
    }
  }

  static FilteredVersesSuccess _filteredVersesLoadSuccess(
      ({
        TaggedVersesSuccess tagged,
        QueryFilter queryFilter,
        ReviewedTodayFilter reviewedTodayFilter,
        SharedFilter sharedFilter,
      }) args) {
    // remove reviewedTodayFilter if there are no verses reviewed today
    final reviewedTodayFilter =
        args.tagged.verses.any((verse) => verse.review == DateService().today)
            ? args.reviewedTodayFilter
            : ReviewedTodayFilter(null);
    // remove sharedFilter if there are no verses reviewed today
    final sharedFilter = args.tagged.verses.any((verse) => verse.shared != null)
        ? args.sharedFilter
        : SharedFilter(null);
    var verses = _applyQuery(args.tagged.verses, args.queryFilter);
    if (args.queryFilter.query.isEmpty) {
      verses = _applyTags(verses, args.tagged.tags, reviewedTodayFilter, sharedFilter);
    }
    return FilteredVersesSuccess(
      verses,
      date: DateService().today,
      queryFilter: args.queryFilter,
      reviewedTodayFilter: reviewedTodayFilter,
      sharedFilter: sharedFilter,
    );
  }

  static List<Verse> _applyQuery(List<Verse> verses, QueryFilter? filter) {
    return verses.where((verse) {
      return filter == null || filter.appliesTo(verse);
    }).toList();
  }

  static List<Verse> _applyTags(List<Verse> verses, List<Tag> tags,
      ReviewedTodayFilter todayFilter, SharedFilter sharedFilter) {
    final isAnySelected =
        _isAnySelected(tags, todayFilter.reviewedToday, sharedFilter.shared);
    final Map<int, Tag> tagsMap = {for (var tag in tags) tag.id: tag};
    return verses
        .where((verse) =>
            (!isAnySelected || _isIncluded(verse, tagsMap, todayFilter, sharedFilter)) &&
            !_isExcluded(verse, tagsMap, todayFilter, sharedFilter))
        .toList();
  }

  static bool _isAnySelected(
      List<Tag> tags, bool? reviewedToday, bool? shared) {
    return reviewedToday != null && reviewedToday ||
        shared != null && shared ||
        tags.any((tag) => tag.included == true);
  }

  static bool _isIncluded(Verse verse, Map<int, Tag> tagsMap,
      ReviewedTodayFilter todayFilter, SharedFilter sharedFilter) {
    return verse.tags.keys.any((id) => tagsMap[id]?.included == true) ||
        todayFilter.isIncluded(verse) ||
        sharedFilter.isIncluded(verse);
  }

  static bool _isExcluded(Verse verse, Map<int, Tag> tagsMap,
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
