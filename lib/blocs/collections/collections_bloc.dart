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

  Future<Batch> fetchCollectionBatch(Query query, {String? cursor}) {
    return service.fetchCollectionBatch(query, cursor: cursor);
  }

  Future<List<Collection>> fetchCollections(Query query, {String? cursor}) {
    return service.fetchCollections(query, cursor: cursor);
  }

  Stream<CollectionsState> _mapSearchDisplayedToState(
      SearchDisplayed event) async* {
    final query = event.visible
        ? state.query.copyWith(search: '')
        : state.query.copyWith(nullValues: ['search']);
    if (!event.visible && state.query.search!.isNotEmpty) {
      add(CollectionsInitiated(query));
    } else {
      yield state.copyWith(query: query);
    }
  }

  Stream<CollectionsState> _mapCollectionsInitiatedToState(
      CollectionsInitiated event) async* {
    yield CollectionsState(query: event.query, fetchStatus: Status.active);
    try {
      final batch = await fetchCollectionBatch(event.query);
      final nextCursor = _extractCursor(batch.next);
      final previousCursor = _extractCursor(batch.previous);
      yield state.copyWith(
          query: event.query,
          fetchStatus: Status.done,
          collections: batch.results,
          nextCursor: nextCursor,
          previousCursor: previousCursor,
          nullValues: [
            if (nextCursor == null) 'nextCursor',
            if (previousCursor == null) 'previousCursor',
          ]);
    } on Exception {
      yield state.copyWith(
        fetchStatus: Status.broken,
      );
    }
  }

  Stream<CollectionsState> _mapCollectionsFetchedToState() async* {
    debugPrint('_mapCollectionsFetchedToState: $state');
    // If in broken state, always try a fresh fetch (like CollectionsInitiated)
    if (state.fetchStatus == Status.broken) {
      yield state.copyWith(fetchStatus: Status.active);
      try {
        final batch = await fetchCollectionBatch(state.query);
        final nextCursor = _extractCursor(batch.next);
        final previousCursor = _extractCursor(batch.previous);
        yield state.copyWith(
          fetchStatus: Status.done,
          collections: batch.results,
          nextCursor: nextCursor,
          previousCursor: previousCursor,
          nullValues: [
            if (nextCursor == null) 'nextCursor',
            if (previousCursor == null) 'previousCursor',
          ],
        );
      } on Exception {
        yield state.copyWith(fetchStatus: Status.broken);
      }
      return;
    }
    if (state.nextCursor == null) {
      yield state;
    } else {
      try {
        yield state.copyWith(fetchStatus: Status.active);
        final batch = await service.fetchCollectionBatch(
          state.query,
          cursor: state.nextCursor,
        );

        if (batch.results.isEmpty) {
          yield state.copyWith(
            fetchStatus: Status.done,
            nullValues: ['nextCursor'],
          );
        } else {
          final nextCursor = _extractCursor(batch.next);
          final previousCursor = _extractCursor(batch.previous);
          yield state.copyWith(
              fetchStatus: Status.done,
              collections: List.of(state.collections)..addAll(batch.results),
              nextCursor: nextCursor,
              previousCursor: previousCursor,
              nullValues: [
                if (nextCursor == null) 'nextCursor',
                if (previousCursor == null) 'previousCursor',
              ]);
        }
      } on Exception {
        yield state.copyWith(fetchStatus: Status.broken);
      }
    }
  }

  String? _extractCursor(String? url) {
    if (url == null) return null;

    final uri = Uri.parse(url);
    return uri.queryParameters['cursor'];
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
  Future<List<Collection>> fetchCollections(Query query, {String? cursor}) {
    final account = I<CurrentAccount>().state;
    if (account != null) {
      return service.fetchImported(account);
    } else {
      throw Exception('Cannot fetch imported collections without account');
    }
  }
}
