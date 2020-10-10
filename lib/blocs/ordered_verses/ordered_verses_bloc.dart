import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:remem_me/blocs/ordered_verses/ordered_verses.dart';
import 'package:remem_me/models/models.dart';
import 'package:verses_repository_core/verses_repository_core.dart';

import '../blocs.dart';

// todo: move business logic to service
class OrderedVersesBloc
    extends Bloc<OrderedVersesEvent, OrderedVersesState> {
  final FilteredVersesBloc filteredBloc;
  StreamSubscription versesSubscription;

  OrderedVersesBloc({@required this.filteredBloc, OrderedVersesState initialState})
      : super(initialState ?? _initialState(filteredBloc.state)) {
    versesSubscription = filteredBloc.listen((state) {
      if (state is FilteredVersesLoadSuccess) {
        add(FilteredVersesUpdated(state.filteredVerses));
      }
    });
  }


  @override
  Stream<OrderedVersesState> mapEventToState(OrderedVersesEvent event) async* {
    if (event is OrderUpdated) {
      yield* mapOrderUpdatedToState(event);
    } else if (event is FilteredVersesUpdated) {
      yield* mapVersesUpdatedToState(event);
    }
  }

  Stream<OrderedVersesState> mapOrderUpdatedToState(
      OrderUpdated event,) async* {
    if (filteredBloc.state is FilteredVersesLoadSuccess) {
      final verses = (filteredBloc.state as FilteredVersesLoadSuccess)
          .filteredVerses;
      yield OrderSuccess(event.order, mapVersesToBox(verses, event.order));
    }
  }


  Stream<OrderedVersesState> mapVersesUpdatedToState(
      FilteredVersesUpdated event,) async* {
    final order = (this.state is OrderSuccess)
        ? (this.state as OrderSuccess).order
        : VerseOrder.ALPHABET;
    yield OrderSuccess(order, mapVersesToBox(event.verses, order));
  }


  List<Verse> mapVersesToBox(List<Verse> verses, VerseOrder order) {
    return _mapVersesToBoxAll(verses, order);
  }


  static OrderedVersesState _initialState(FilteredVersesState filteredState) {
    if (filteredState is FilteredVersesLoadSuccess) {
      return OrderSuccess(VerseOrder
          .ALPHABET, _mapVersesToBoxAll(filteredState.filteredVerses, VerseOrder.ALPHABET));
    } else {
      return OrderInProgress();
    }
  }


  static List<Verse> _mapVersesToBoxAll(List<Verse> verses, VerseOrder order) {  // move to service
    final result = verses.where((verse) {
      return true;
    }).toList();
    result.sort(compare(order));
    return result;
  }


  static int Function(Verse, Verse) compare(VerseOrder order) {  // move to service
    switch (order) {
      case VerseOrder.ALPHABET:
        return (a, b) => a.reference.compareTo(b.reference);
      case VerseOrder.BIBLE:
        return (a, b) => a.passage.compareTo(b.passage);
      case VerseOrder.TOPIC:
      // TODO: Handle this case.
        break;
      case VerseOrder.DATE:
      // TODO: Handle this case.
        break;
      case VerseOrder.PROGRESS:
      // TODO: Handle this case.
        break;
      case VerseOrder.RANDOM:
      // TODO: Handle this case.
        break;
    }
  }


  @override
  Future<void> close() {
    versesSubscription.cancel();
    return super.close();
  }
}
