import 'dart:async';
import 'dart:convert';

import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:meta/meta.dart';
import 'package:equatable/equatable.dart';
import 'package:http/http.dart' as http;
import 'package:remem_me/models/collections/collection.dart';
import 'package:remem_me/models/collections/collections.dart';
import 'package:remem_me/models/collections/fetch_status.dart';
import 'package:remem_me/models/collections/query.dart';
import 'package:rxdart/rxdart.dart';

part 'collections_event.dart';

part 'collections_state.dart';

const _fetchLimit = 20;
// const _host = '10.0.2.2:8080'; // works with virtual device
// const _host = '192.168.1.11:8000';  // lan
const _host = '192.168.1.111:8000'; // lan
// const _host = '192.168.43.224:8000';  // lan
// const _host = '127.0.0.1:8000';  // localhost
// const _host = 'rpl.remem.me';  // production

class CollectionsBloc extends Bloc<CollectionsEvent, CollectionsState> {
  final http.Client httpClient;

  CollectionsBloc({@required this.httpClient})
      : super(const CollectionsState());

  @override
  Stream<Transition<CollectionsEvent, CollectionsState>> transformEvents(
    Stream<CollectionsEvent> events,
    TransitionFunction<CollectionsEvent, CollectionsState> transitionFn,
  ) {
    return super.transformEvents(
      events.debounceTime(const Duration(milliseconds: 500)),
      transitionFn,
    );
  }

  @override
  Stream<CollectionsState> mapEventToState(CollectionsEvent event) async* {
    if (event is CollectionsInitiated) {
      yield await _mapCollectionsInitiatedToState(event);
    } else if (event is CollectionsFetched) {
      yield await _mapCollectionsFetchedToState(state);
    }
  }

  Future<CollectionsState> _mapCollectionsInitiatedToState(
      CollectionsInitiated event) async {
    try {
      final collections = await _fetchCollections(event.query);
      return state.copyWith(
        query: event.query,
        fetchStatus: FetchStatus.SUCCESS,
        collections: collections,
        hasReachedMax: _hasReachedMax(collections.length),
      );
    } on Exception {
      return state.copyWith(fetchStatus: FetchStatus.FAILURE);
    }
  }

  Future<CollectionsState> _mapCollectionsFetchedToState(
      CollectionsState state) async {
    print('_mapCollectionsFetchedToState: $state');
    if (state.hasReachedMax) return state;
    try {
      final collections = await _fetchCollections(state.query,
          offset: state.collections.length);
      return collections.isEmpty
          ? state.copyWith(hasReachedMax: true)
          : state.copyWith(
              fetchStatus: FetchStatus.SUCCESS,
              collections: List.of(state.collections)..addAll(collections),
              hasReachedMax: _hasReachedMax(collections.length),
            );
    } on Exception {
      return state.copyWith(fetchStatus: FetchStatus.FAILURE);
    }
  }

  Future<List<Collection>> _fetchCollections(Query query, {offset = 0}) async {
    print('_fetchCollections: $state');
    print('_fetchCollections: $query');
    var ordering = '';
    switch(query.order) {}

    final uri = Uri.http(_host, '/v1/collections/', {
      'search': query.search,
      'language': query.language,
      'ordering': _ordering(query.order),
      'limit': _fetchLimit.toString(),
      'offset': offset.toString()
    });
    final response = await httpClient.get(uri);
    if (response.statusCode == 200) {
      final body = json.decode(utf8.decode(response.body.codeUnits));
      return Batch.fromJson(body).results;
    }
    throw Exception('error fetching collections');
  }
  
  _ordering(CollectionOrder order) {
    switch(order) {
      case CollectionOrder.featured:
        return '-${describeEnum(CollectionOrder.featured)},-${describeEnum(CollectionOrder.downloads)}';
      case CollectionOrder.downloads:
        return '-' + describeEnum(order);
      default:
        return describeEnum(order);
    }
  }

  bool _hasReachedMax(int collectionsCount) =>
      collectionsCount < _fetchLimit;
}

class Batch {
  final int count;
  final String next;
  final String previous;
  final List<Collection> results;

  Batch(this.count, this.next, this.previous, this.results);

  static Batch fromJson(Map<String, Object> json) {
    return Batch(
        json['count'] as int,
        json['next'] as String,
        json['previous'] as String,
        (json['results'] as List).map((dynamic json) {
          return Collection.fromJson(json);
        }).toList());
  }
}
