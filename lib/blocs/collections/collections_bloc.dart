import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:remem_me/models/collections/collections.dart';
import 'package:remem_me/models/status.dart';
import 'package:remem_me/services/collection_service.dart';
import 'package:rxdart/rxdart.dart';

import '../blocs.dart';

part 'collections_event.dart';
part 'collections_state.dart';

class CollectionsBloc extends Bloc<CollectionsEvent, CollectionsState> {
  final CollectionService service;

  EventTransformer<CollectionsEvent> debounce<CollectionsEvent>() {
    return (events, mapper) =>
        events.debounceTime(const Duration(milliseconds: 500)).flatMap(mapper);
  }

  CollectionsBloc(this.service) : super(const CollectionsState()) {
    on<CollectionsEvent>(
            (event, emit) => emit.forEach(mapEventToState(event),
            onData: (CollectionsState result) => result),
        transformer: debounce());  // process events sequentially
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

  Future<List<Collection>> fetchCollections(Query query) {
    return service.fetchCollections(query);
  }

  Stream<CollectionsState> _mapSearchDisplayedToState(
      SearchDisplayed event) async* {
    yield state.copyWith(isSearchVisible: event.visible);
  }

  Stream<CollectionsState> _mapCollectionsInitiatedToState(
      CollectionsInitiated event) async* {
    yield CollectionsState(
        isSearchVisible: event.isSearchVisible ?? false, query: event.query);
    try {
      final collections = await fetchCollections(event.query);
      yield state.copyWith(
        query: event.query,
        fetchStatus: Status.done,
        collections: collections,
        hasReachedMax: service.hasReachedMax(collections.length),
        isSearchVisible: event.isSearchVisible ?? state.isSearchVisible,
      );
    } on Exception {
      yield state.copyWith(
        fetchStatus: Status.broken,
        isSearchVisible: event.isSearchVisible ?? state.isSearchVisible,
      );
    }
  }

  Stream<CollectionsState> _mapCollectionsFetchedToState() async* {
    print('_mapCollectionsFetchedToState: $state');
    if (state.hasReachedMax)
      yield state;
    else
      try {
        final collections = await service.fetchCollections(state.query,
            offset: state.collections.length);
        yield collections.isEmpty
            ? state.copyWith(hasReachedMax: true)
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


class ImportedBloc extends CollectionsBloc {
  final AccountsBloc accountsBloc;

  ImportedBloc(CollectionService service, {required this.accountsBloc})
      : super(service);

  Future<List<Collection>> fetchCollections(Query query) {
    final accountsState = accountsBloc.state;
    if (accountsState is AccountsLoadSuccess) {
      final account = accountsState.currentAccount!;
      return service.fetchImported(account);
    } else {
      throw Exception('Cannot fetch imported collections without account');
    }
  }
}
