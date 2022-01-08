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

  CollectionsState same(CollectionsState result) => result;
  EventTransformer<CollectionsEvent> debounce<CollectionsEvent>() {
    return (events, mapper) =>
        events.debounceTime(const Duration(milliseconds: 500)).flatMap(mapper);
  }

  CollectionsBloc(this.service) : super(const CollectionsState()) {
    registerEvents();
  }

  void registerEvents() {
    on<SearchDisplayed>(
        (event, emit) =>
            emit.forEach(_mapSearchDisplayedToState(event), onData: same),
        transformer: debounce());
    on<CollectionsInitiated>(
        (event, emit) =>
            emit.forEach(_mapCollectionsInitiatedToState(event), onData: same),
        transformer: debounce());
    on<CollectionsFetched>(
        (event, emit) =>
            emit.forEach(_mapCollectionsFetchedToState(), onData: same),
        transformer: debounce());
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
