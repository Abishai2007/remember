import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:bloc/bloc.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:equatable/equatable.dart';
import 'package:remem_me/models/collections/collections.dart';
import 'package:remem_me/models/status.dart';
import 'package:remem_me/services/collection_service.dart';
import 'package:repository/repository.dart';
import 'package:rxdart/rxdart.dart';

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
        transformer: _eventTransformer());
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

  /// Event transformer that applies different strategies per event type:
  /// - CollectionsInitiated (search): debounce 300ms (wait for typing to stop)
  /// - CollectionsFetched (pagination): throttle 100ms (act immediately, ignore spam)
  /// - SearchDisplayed: immediate (UI toggle)
  EventTransformer<CollectionsEvent> _eventTransformer() {
    return (events, mapper) {
      final searchEvents = events
          .where((event) => event is CollectionsInitiated)
          .debounceTime(const Duration(milliseconds: 300));
      final paginationEvents = events
          .where((event) => event is CollectionsFetched)
          .throttleTime(const Duration(milliseconds: 100));
      final immediateEvents = events
          .where((event) => event is SearchDisplayed);
      return MergeStream([searchEvents, paginationEvents, immediateEvents])
          .flatMap(mapper);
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
    yield CollectionsState(query: event.query, fetchStatus: Status.active);
    try {
      final collections = await service.fetchCollections(event.query);
      yield state.copyWith(
        query: event.query,
        fetchStatus: Status.done,
        collections: collections,
        hasReachedMax: service.hasReachedMax(collections.length),
      );
    } on Exception {
      yield state.copyWith(
        fetchStatus: Status.broken,
      );
    }
  }

  Stream<CollectionsState> _mapCollectionsFetchedToState() async* {
    if (state.hasReachedMax || state.fetchStatus == Status.active) {
      yield state;
    } else {
      try {
        yield state.copyWith(fetchStatus: Status.active);
        final collections = await service.fetchCollections(state.query,
            offset: state.collections.length);
        yield collections.isEmpty
            ? state.copyWith(fetchStatus: Status.done, hasReachedMax: true)
            : state.copyWith(
                fetchStatus: Status.done,
                collections: List.of(state.collections)..addAll(collections),
                hasReachedMax: service.hasReachedMax(collections.length),
              );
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
