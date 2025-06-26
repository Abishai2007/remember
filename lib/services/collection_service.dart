import 'dart:async';
import 'dart:convert';

import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:remem_me/models/collections/collections.dart';
import 'package:remem_me/models/models.dart';
import 'package:repository/repository.dart';

class CollectionService {
  static CollectionService? _instance;
  late http.Client httpClient;

  factory CollectionService() {
    _instance ??= CollectionService._internal();
    return _instance!;
  }

  CollectionService._internal() {
    httpClient = I<http.Client>();
  }

  // Add a method to reset the singleton for testing
  @visibleForTesting
  static void resetInstance() {
    _instance = null;
  }

  Future<Batch> fetchCollectionBatch(Query query,
      {required int limit, required int offset, Account? account}) async {
    final params = <String, String>{
      'limit': limit.toString(),
      'offset': offset.toString(),
    };

    if (query.search?.isNotEmpty == true) params['search'] = query.search!;
    if (query.language?.isNotEmpty == true) params['language'] = query.language!;
    params['ordering'] = _ordering(query.order);

    if (query.importedOnly && account != null) {
      params['imported_by'] = account.id.toString();
    }

    return _fetchBatch(params, 'Error fetching collections');
  }

  Future<Batch> _fetchBatch(Map<String, String> params, String errorMessage) async {
    final uri = await replicationUri('/v1/collections/', params);
    final response = await httpClient.get(uri);
    if (response.statusCode == 200) {
      final body = json.decode(response.body);
      return Batch.fromJson(body);
    }
    throw FetchException(response.statusCode, errorMessage);
  }

  Future<Collection> fetchCollection(int id) async {
    final uri = await replicationUri('/v1/collections/${id.toString()}/');
    final response = await httpClient.get(uri);
    if (response.statusCode == 200) {
      final body = json.decode(response.body);
      final collection = Collection.fromJson(body);
      if (collection.verses.isNotEmpty) return collection; // RETURN
      throw FetchException(
          response.statusCode, 'Collection with id $id has no verses');
    }
    throw FetchException(
        response.statusCode, 'Error fetching collection with id: $id');
  }

  String _ordering(CollectionOrder order) {
    switch (order) {
      case CollectionOrder.featured:
        return '-${describeEnum(CollectionOrder.featured)},-${describeEnum(CollectionOrder.downloads)}';
      case CollectionOrder.downloads:
      case CollectionOrder.created:
        return '-${describeEnum(order)}';
      default:
        return describeEnum(order);
    }
  }
}

class Batch {
  final int? count;
  final List<Collection> results;

  Batch(this.count, this.results);

  static Batch fromJson(Map<String, dynamic> json) {
    return Batch(
        json['count'] as int?,
        (json['results'] as List).map((dynamic json) {
          return Collection.fromJson(json);
        }).toList());
  }
}
