import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';
import 'package:remem_me/blocs/verse/verse.dart';
import 'package:repository_core/repository_core.dart';

import 'filtered_verses_event.dart';
import 'filtered_verses_state.dart';

class FilteredVersesBloc extends Bloc<FilteredVersesEvent, FilteredVersesState> {
  final VersesBloc versesBloc;
  StreamSubscription versesSubscription;

  FilteredVersesBloc({@required this.versesBloc})
      : super(
    versesBloc.state is VersesLoadSuccess
        ? FilteredVersesLoadSuccess(
      (versesBloc.state as VersesLoadSuccess).verses,
      VisibilityFilter.ALL,
    )
        : FilteredVersesLoadInProgress(),
  ) {
    versesSubscription = versesBloc.listen((state) {
      if (state is VersesLoadSuccess) {
        add(VersesUpdated((versesBloc.state as VersesLoadSuccess).verses));
      }
    });
  }

  @override
  Stream<FilteredVersesState> mapEventToState(FilteredVersesEvent event) async* {
    if (event is FilterUpdated) {
      yield* _mapUpdateFilterToState(event);
    } else if (event is VersesUpdated) {
      yield* _mapVersesUpdatedToState(event);
    }
  }

  Stream<FilteredVersesState> _mapUpdateFilterToState(
      FilterUpdated event,
      ) async* {
    if (versesBloc.state is VersesLoadSuccess) {
      yield FilteredVersesLoadSuccess(
        _mapVersesToFilteredVerses(
          (versesBloc.state as VersesLoadSuccess).verses,
          event.filter,
        ),
        event.filter,
      );
    }
  }

  Stream<FilteredVersesState> _mapVersesUpdatedToState(
      VersesUpdated event,
      ) async* {
    final visibilityFilter = state is FilteredVersesLoadSuccess
        ? (state as FilteredVersesLoadSuccess).activeFilter
        : VisibilityFilter.ALL;
    yield FilteredVersesLoadSuccess(
      _mapVersesToFilteredVerses(
        (versesBloc.state as VersesLoadSuccess).verses,
        visibilityFilter,
      ),
      visibilityFilter,
    );
  }

  List<Verse> _mapVersesToFilteredVerses(
      List<Verse> verses, VisibilityFilter filter) {
    return verses.where((verse) {
      if (filter == VisibilityFilter.ALL) {
        return true;
      } else if (filter == VisibilityFilter.ACTIVE) {
        return !verse.selected;
      } else {
        return verse.selected;
      }
    }).toList();
  }

  @override
  Future<void> close() {
    versesSubscription.cancel();
    return super.close();
  }
}