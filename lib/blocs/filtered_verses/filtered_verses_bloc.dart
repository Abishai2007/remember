import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:remem_me/blocs/filtered_verses/filtered_verses.dart';
import 'package:remem_me/blocs/verses/verses.dart';
import 'package:remem_me/models/models.dart';
import 'package:verses_repository_core/verses_repository_core.dart';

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
                    BoxTab.NEW:
                        (versesBloc.state as VersesLoadSuccess).verses,
                    BoxTab.DUE:
                        (versesBloc.state as VersesLoadSuccess).verses,
                    BoxTab.KNOWN:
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
      yield FilteredVersesLoadSuccess(
        filteredVerses: _mapVersesToFilteredVerses(
          (versesBloc.state as VersesLoadSuccess).verses,
          event.filter,
        ),
        boxes: {
          BoxTab.NEW: _mapVersesToBox(
            (versesBloc.state as VersesLoadSuccess).verses,
            BoxTab.NEW,
          ),
          BoxTab.DUE: _mapVersesToBox(
            (versesBloc.state as VersesLoadSuccess).verses,
            BoxTab.DUE,
          ),
          BoxTab.KNOWN: _mapVersesToBox(
            (versesBloc.state as VersesLoadSuccess).verses,
            BoxTab.KNOWN,
          ),
        },
        activeFilter: event.filter,
      );
    }
  }

  Stream<FilteredVersesState> _mapVersesUpdatedToState(
    VersesUpdated event,
  ) async* {
    final visibilityFilter = state is FilteredVersesLoadSuccess
        ? (state as FilteredVersesLoadSuccess).activeFilter
        : VisibilityFilter();
    yield FilteredVersesLoadSuccess(
      filteredVerses: _mapVersesToFilteredVerses(
        (versesBloc.state as VersesLoadSuccess).verses,
        visibilityFilter,
      ),
      boxes: {
        BoxTab.NEW: _mapVersesToBox(
          (versesBloc.state as VersesLoadSuccess).verses,
          BoxTab.NEW,
        ),
        BoxTab.DUE: _mapVersesToBox(
          (versesBloc.state as VersesLoadSuccess).verses,
          BoxTab.DUE,
        ),
        BoxTab.KNOWN: _mapVersesToBox(
          (versesBloc.state as VersesLoadSuccess).verses,
          BoxTab.KNOWN,
        ),
      },
      activeFilter: visibilityFilter,
    );
  }

  List<Verse> _mapVersesToBox(
      List<Verse> verses, BoxTab tab) {
    return verses.where((verse) {
      if (tab == BoxTab.NEW) {
        return true;
      } else if (tab == BoxTab.KNOWN) {
        return !verse.due;
      } else {
        return verse.due;
      }
    }).toList();
  }

  List<Verse> _mapVersesToFilteredVerses(
      List<Verse> verses, VisibilityFilter filter) {
    return verses.where((verse) {
      return true;  // todo: return true if filter matched
    }).toList();
  }

  @override
  Future<void> close() {
    versesSubscription.cancel();
    return super.close();
  }
}
