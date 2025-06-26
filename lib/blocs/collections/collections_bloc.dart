import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:bloc/bloc.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:remem_me/models/collections/collections.dart';
import 'package:remem_me/models/status.dart';
import 'package:remem_me/services/collection_service.dart';
import 'package:repository/repository.dart';
import 'package:rxdart/rxdart.dart';

import '../current_account/current_account.dart';
import '../blocs.dart';

part 'collections_event.dart';

part 'collections_state.dart';

class CollectionsBloc extends Bloc<CollectionsEvent, CollectionsState> {
  late final CollectionService service;
  StreamSubscription? _connectionSubscription;

  CollectionsBloc({CollectionsState initialState = const CollectionsState()})
      : super(initialState) {
    service = I<CollectionService>();
    on<CollectionsEvent>(
        (event, emit) => emit.forEach(mapEventToState(event),
            onData: (CollectionsState result) => result),
        transformer: debounce());
    if (I.isRegistered<ConnectivityCubit>()) {
      _connectionSubscription = I<ConnectivityCubit>()
          .stream
          .skip(1)
          .where((result) => result != ConnectivityResult.none)
          .listen((ConnectivityResult result) {
        if (state.fetchStatus == Status.broken) {
          add(CollectionsFetched());
        }
      });
    }
  }

  EventTransformer<CollectionsEvent> debounce<CollectionsEvent>() {
    return (events, mapper) {
      final debouncedEvents = events
          .where((event) => event is! SearchDisplayed)
          .debounceTime(const Duration(milliseconds: 500));
      final notDebouncedEvents =
          events.where((event) => event is SearchDisplayed);
      return MergeStream([debouncedEvents, notDebouncedEvents]).flatMap(mapper);
    };
  }

  Stream<CollectionsState> mapEventToState(CollectionsEvent event) async* {
    if (event is SearchDisplayed) {
      yield* _mapSearchDisplayedToState(event);
    } else if (event is CollectionsInitiated) {
      yield* _mapCollectionsInitiatedToState(event);
    } else if (event is CollectionsFetched) {
      yield* _mapCollectionsFetchedToState();
    }
  }


  Stream<CollectionsState> _mapSearchDisplayedToState(
      SearchDisplayed event) async* {
    final query = event.visible
        ? state.query.copyWith(search: '')
        : state.query.copyWith(nullValues: ['search']);
    if (!event.visible && state.query.search!.isNotEmpty) {
      // Reset offset when search is cleared and was not empty
      // Simply pass the query; the bloc handles offset for initiated events.
      add(CollectionsInitiated(query));
    } else {
      yield state.copyWith(query: query);
    }
  }

  Stream<CollectionsState> _mapCollectionsInitiatedToState(
      CollectionsInitiated event) async* {
    // When initiated, offset is 0, pass the current limit from state or a default.
    yield CollectionsState(query: event.query, fetchStatus: Status.active, limit: state.limit, offset: 0);
    try {
      final batch = await service.fetchCollectionBatch(event.query, offset: 0, limit: state.limit);
      yield state.copyWith(
        query: event.query,
        fetchStatus: Status.done,
        collections: batch.results,
        offset: 0, // Initial fetch, offset is 0
        limit: state.limit,
        hasReachedMax: batch.results.length < state.limit, // Check if fewer items were returned than the limit
      );
    } on Exception {
      yield state.copyWith(
        fetchStatus: Status.broken,
      );
    }
  }

  Stream<CollectionsState> _mapCollectionsFetchedToState() async* {
    if (state.hasReachedMax) {
      yield state;
    } else {
      try {
        yield state.copyWith(fetchStatus: Status.active);
        // Fetch next batch using current offset + limit (which becomes the new offset)
        final newOffset = state.offset + state.limit;
        final batch = await service.fetchCollectionBatch(
          state.query,
          offset: newOffset,
          limit: state.limit,
        );

        if (batch.results.isEmpty) {
          yield state.copyWith(
            fetchStatus: Status.done,
            hasReachedMax: true,
          );
        } else {
          yield state.copyWith(
            fetchStatus: Status.done,
            collections: List.of(state.collections)..addAll(batch.results),
            offset: newOffset, // Update offset
            hasReachedMax: batch.results.length < state.limit,
          );
        }
      } on Exception {
        yield state.copyWith(fetchStatus: Status.broken);
      }
    }
  }

  @override
  Future<void> close() {
    _connectionSubscription?.cancel();
    return super.close();
  }
}
