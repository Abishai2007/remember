import 'dart:async';
import 'dart:convert';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:equatable/equatable.dart';
import 'package:http/http.dart' as http;
import 'package:collections/collections.dart';
import 'package:rxdart/rxdart.dart';
import '../../const.dart';


part 'collections_event.dart';
part 'collections_state.dart';

const _fetchLimit = 20;

class CollectionsBloc extends Bloc<CollectionsEvent, CollectionsState> {
  final http.Client httpClient;

  CollectionsBloc(
      {@required this.httpClient})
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
    if (event is CollectionsFetched) {
      yield await _mapCollectionsFetchedToState(state);
    }
  }

  Future<CollectionsState> _mapCollectionsFetchedToState(CollectionsState state) async {
    if (state.hasReachedMax) return state;
    try {
      if (state.fetchStatus == FetchStatus.INITIAL) {
        final collections = await _fetchCollections();
        return state.copyWith(
          fetchStatus: FetchStatus.SUCCESS,
          collections: collections,
          hasReachedMax: _hasReachedMax(collections.length),
        );
      }
      final collections = await _fetchCollections(state.collections.length);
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

  Future<List<Collection>> _fetchCollections([int offset = 0]) async {
    final uri = Uri.http(
        COLLECTIONS_SERVER, '/v1/collections/', {'limit': 10.toString(), 'offset': offset.toString()});
    final response = await httpClient.get(uri);
/*    final response = await httpClient.get(
      'https://jsonplaceholder.typicode.com/collections?_start=$startIndex&_limit=$_fetchLimit',
    );*/
    if (response.statusCode == 200) {
      // jsonDecode(utf8.decode(response.body.codeUnits))
      final body = json.decode(utf8.decode(response.body.codeUnits));
      return Batch.fromJson(body).results;
    }
    throw Exception('error fetching collections');
  }

  bool _hasReachedMax(int collectionsCount) => collectionsCount < _fetchLimit ? false : true;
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
      }).toList()
    );
  }
}
