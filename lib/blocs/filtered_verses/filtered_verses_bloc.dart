import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:remem_me/blocs/filtered_verses/filtered_verses.dart';
import 'package:remem_me/blocs/verses/verses.dart';
import 'package:remem_me/models/models.dart';
import 'package:repository_core/repository_core.dart';

// todo: move business logic to service
class FilteredVersesBloc
    extends Bloc<FilteredVersesEvent, FilteredVersesState> {
  final VersesBloc versesBloc;
  StreamSubscription versesSubscription;


  FilteredVersesBloc({@required this.versesBloc})
      : super(
          versesBloc.state is VersesLoadSuccess
              ? FilteredVersesLoadSuccess(
                  filteredVerses:
                      (versesBloc.state as VersesLoadSuccess).verses,
                  boxes: {
                    Box.NEW:
                        (versesBloc.state as VersesLoadSuccess).verses,
                    Box.DUE:
                        (versesBloc.state as VersesLoadSuccess).verses,
                    Box.KNOWN:
                        (versesBloc.state as VersesLoadSuccess).verses,
                  },
                  activeFilter: VisibilityFilter(),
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
  Stream<FilteredVersesState> mapEventToState(
      FilteredVersesEvent event) async* {
    if (event is FilterUpdated) {
      yield* _mapFilterUpdatedToState(event);
    } else if (event is VersesUpdated) {
      yield* _mapVersesUpdatedToState(event);
    }
  }


  Stream<FilteredVersesState> _mapFilterUpdatedToState(
    FilterUpdated event,
  ) async* {
    if (versesBloc.state is VersesLoadSuccess) {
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
    yield _filteredVersesLoadSuccess(visibilityFilter);
  }


  FilteredVersesLoadSuccess _filteredVersesLoadSuccess(VisibilityFilter visibilityFilter) {
    final verses = _mapVersesToFilteredVerses(
      (versesBloc.state as VersesLoadSuccess).verses,
      visibilityFilter,
    );
    return FilteredVersesLoadSuccess(
    filteredVerses: verses,
    boxes: {
      Box.NEW: _mapVersesToBox(verses, Box.NEW,),
      Box.DUE: _mapVersesToBox(verses, Box.DUE,),
      Box.KNOWN: _mapVersesToBox(verses, Box.KNOWN,),
    },
    activeFilter: visibilityFilter,
  );
  }


  List<Verse> _mapVersesToBox(
      List<Verse> verses, Box tab) {
    return verses.where((verse) {
      if (tab == Box.NEW) {
        return true;
      } else if (tab == Box.KNOWN) {
        return !verse.due;
      } else {
        return verse.due;
      }
    }).toList();
  }


  List<Verse> _mapVersesToFilteredVerses(
      List<Verse> verses, VisibilityFilter filter) {
    return verses.where((verse) {
      return filter.query == null || filter.query.isEmpty ||
          verse.reference.toLowerCase().startsWith(filter.query.toLowerCase()) ||
          verse.passage.toLowerCase().contains(filter.query.toLowerCase());
    }).toList();
  }


  @override
  Future<void> close() {
    versesSubscription.cancel();
    return super.close();
  }
}
