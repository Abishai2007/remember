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

  // Assuming CollectionService.fetchCollectionBatch is updated to accept offset and limit
  Future<Batch> fetchCollectionBatch(Query query, {required int offset, required int limit}) {
    return service.fetchCollectionBatch(query, offset: offset, limit: limit);
  }

  // Assuming CollectionService.fetchCollections is updated (if used directly, otherwise this might be removed or adapted)
  Future<List<Collection>> fetchCollections(Query query, {required int offset, required int limit}) {
    return service.fetchCollections(query, offset: offset, limit: limit);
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
      final batch = await fetchCollectionBatch(event.query, offset: 0, limit: state.limit);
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
        final batch = await fetchCollectionBatch(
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

class ImportedBloc extends CollectionsBloc {
  ImportedBloc();

  @override
  Future<List<Collection>> fetchCollections(Query query, {required int offset, required int limit}) {
    // If fetchImported also needs pagination, it should be updated.
    // Otherwise, if it fetches all, this override might need to be re-evaluated
    // or the service.fetchImported needs to align with limit/offset.
    // For now, assuming fetchImported will be updated or handles this.
    final account = I<CurrentAccount>().state;
    if (account != null) {
      // This line will likely need adjustment based on how fetchImported is changed.
      // It might need to pass offset and limit, or it might fetch all and then the bloc slices it,
      // or it might not be paginated at all.
      // For now, let's assume it's updated to accept offset/limit.
      return service.fetchImported(account, offset: offset, limit: limit);
    } else {
      throw Exception('Cannot fetch imported collections without account');
    }
  }
}