import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:remem_me/blocs/ordered_verses/ordered_verses.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/verse_service.dart';
import 'package:repository_core/repository_core.dart';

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
    } else if (event is SelectionUpdated) {
      yield* mapSelectionUpdatedToState(event);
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


  Stream<OrderedVersesState> mapSelectionUpdatedToState(
      SelectionUpdated event,) async* {
    if (state is OrderSuccess) {
      yield (state as OrderSuccess).copyWith(selection: event.indices);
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
    return VerseService().mapVersesToBoxAll(verses, order);
  }


  static OrderedVersesState _initialState(FilteredVersesState filteredState) {
    if (filteredState is FilteredVersesLoadSuccess) {
      return OrderSuccess(VerseOrder
          .ALPHABET, VerseService().mapVersesToBoxAll(filteredState.filteredVerses, VerseOrder.ALPHABET));
    } else {
      return OrderInProgress();
    }
  }


  @override
  Future<void> close() {
    versesSubscription.cancel();
    return super.close();
  }
}
