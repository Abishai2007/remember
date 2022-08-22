import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/models/models.dart';
import 'package:rxdart/rxdart.dart';

import '../../services/home_widget_service.dart';
import '../blocs.dart';

class FilteredVersesBloc
    extends Bloc<FilteredVersesEvent, FilteredVersesState> {
  late TaggedVersesBloc versesBloc;
  late StreamSubscription versesSubscription;
  late StreamSubscription homeWidgetSubscription;

  FilteredVersesBloc()
      : super(_initialState()) {
    versesBloc = di.get<TaggedVersesBloc>();
    on<FilteredVersesEvent>(
        (event, emit) => emit.forEach(mapEventToState(event),
            onData: (FilteredVersesState result) => result),
        transformer: sequential()); // process events sequentially
    versesSubscription = versesBloc.stream
        .startWith(versesBloc.state)
        .listen(_versesBlocUpdated);
    homeWidgetSubscription = stream.listen((state) {
      if (!kIsWeb && state is FilteredVersesLoadSuccess) {
        di.get<HomeWidgetService>().updateStackWidget(state.filteredVerses);
      }
    });
  }

  static FilteredVersesState _initialState() {
    final versesBloc = di.get<TaggedVersesBloc>();
    switch (versesBloc.state.runtimeType) {
      case TaggedVersesSuccess:
        return FilteredVersesLoadSuccess(
          filteredVerses: (versesBloc.state as TaggedVersesSuccess).verses,
          activeFilter: VisibilityFilter(),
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
    } else if (event is TaggingFailed) {
      yield FilterFailure();
    }
  }

  Stream<FilteredVersesState> _mapFilteredVersesReloadedToState() async* {
    yield FilterInProgress();
  }

  Stream<FilteredVersesState> _mapSearchFilterUpdatedToState(
    SearchFilterUpdated event,
  ) async* {
    if (state is FilteredVersesLoadSuccess) {
      final visibilityFilter = (state as FilteredVersesLoadSuccess)
          .activeFilter!
          .copyWith(query: event.query);
      yield _filteredVersesLoadSuccess(visibilityFilter);
    }
  }

  Stream<FilteredVersesState> _mapReviewedTodayFilterUpdatedToState(
    ReviewedTodayFilterUpdated event,
  ) async* {
    if (state is FilteredVersesLoadSuccess) {
      final prevFilter = (state as FilteredVersesLoadSuccess).activeFilter!;
      final visibilityFilter = event.value == null
          ? prevFilter.copyWith(nullValues: ['reviewedToday'])
          : prevFilter.copyWith(reviewedToday: event.value);
      yield _filteredVersesLoadSuccess(visibilityFilter);
    }
  }

  Stream<FilteredVersesState> _mapVersesLoadedToState(
    TaggedVersesLoaded event,
  ) async* {
    final visibilityFilter = state is FilteredVersesLoadSuccess
        ? (state as FilteredVersesLoadSuccess).activeFilter
        : VisibilityFilter();
    if (versesBloc.state is TaggedVersesSuccess) {
      yield _filteredVersesLoadSuccess(visibilityFilter);
    }
  }

  Stream<FilteredVersesState> _mapVersesUpdatedToState() async* {
    final FilteredVersesState? _state = state;
    if (_state is FilteredVersesLoadSuccess) {
      yield _state.copyWith(isUpdating: true);
    }
  }

  FilteredVersesLoadSuccess _filteredVersesLoadSuccess(
      VisibilityFilter? visibilityFilter) {
    var verses = _mapVersesToFilteredVerses(
      (versesBloc.state as TaggedVersesSuccess).verses,
      visibilityFilter,
    );
    return FilteredVersesLoadSuccess(
      filteredVerses: verses,
      activeFilter: visibilityFilter,
    );
  }

  List<Verse> _mapVersesToFilteredVerses(
      List<Verse> verses, VisibilityFilter? filter) {
    return verses.where((verse) {
      return filter == null || filter.appliesTo(verse);
    }).toList();
  }

  @override
  Future<void> close() {
    versesSubscription.cancel();
    homeWidgetSubscription.cancel();
    return super.close();
  }
}
