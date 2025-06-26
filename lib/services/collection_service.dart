import 'dart:async';
import 'dart:convert';

import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:remem_me/models/collections/collections.dart';
import 'package:remem_me/models/models.dart';
import 'package:repository/repository.dart';

// const _fetchLimit = 20; // This can be managed by the Bloc or passed in now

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
    final params = {
      'search': query.search,
      'language': query.language,
      'ordering': _ordering(query.order),
      'limit': limit.toString(),
      'offset': offset.toString(),
    };
    if (query.importedOnly && account != null) {
      params['imported_by'] = account.id.toString();
    }
    final uri = await replicationUri('/v1/collections/', params);
    final response = await httpClient.get(uri);
    if (response.statusCode == 200) {
      final body = json.decode(response.body);
      return Batch.fromJson(body);
    }
    throw FetchException(response.statusCode, 'Error fetching collections');
  }

  Future<List<Collection>> fetchCollections(Query query,
      {required int limit, required int offset, Account? account}) async {
    final batch = await fetchCollectionBatch(query, limit: limit, offset: offset, account: account);
    return batch.results;
  }

  Future<List<Collection>> fetchImported(Account account, {required int limit, required int offset}) async {
    final params = {
      'imported_by': account.id.toString(),
      'ordering': 'name',
      'limit': limit.toString(),
      'offset': offset.toString(),
    };
    final uri = await replicationUri('/v1/collections/', params);
    final response = await httpClient.get(uri);
    if (response.statusCode == 200) {
      final body = json.decode(response.body);
      // Assuming the API returns a list directly for this endpoint, or a paginated response
      // If it's a paginated response like Batch, this parsing needs to match Batch.fromJson
      if (body is Map && body.containsKey('results')) {
         return (body['results'] as List).map((dynamic json) {
          return Collection.fromJson(json);
        }).toList();
      } else if (body is List) { // If it directly returns a list (less likely for paginated)
        return (body as List).map((dynamic json) {
          return Collection.fromJson(json);
        }).toList();
      }
      // Fallback for original structure if API hasn't changed for this specific endpoint
      // and if it's not paginated and returns a direct list.
      // However, to align with limit/offset, it should ideally return a Batch-like structure.
      // For now, assuming it might return a list if not a full Batch object.
      // This part might need adjustment based on actual API response for fetchImported.
       throw FetchException(response.statusCode, 'Unexpected response format for imported collections');
    }
    throw FetchException(
        response.statusCode, 'Error fetching imported collections');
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
  final int? count; // Total number of items available on the server
  // final String? next; // Removed for limit-offset
  // final String? previous; // Removed for limit-offset
  final List<Collection> results;

  Batch(this.count, this.results);

  static Batch fromJson(Map<String, dynamic> json) {
    return Batch(
        json['count'] as int?,
        // json['next'] as String?, // Removed
        // json['previous'] as String?, // Removed
        (json['results'] as List).map((dynamic json) {
          return Collection.fromJson(json);
        }).toList());
  }
}
