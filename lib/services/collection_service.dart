import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:remem_me/models/collections/collections.dart';
import 'package:remem_me/models/metrics/metrics.dart';
import 'package:remem_me/models/models.dart';
import 'package:repository/repository.dart';

const _fetchLimit = 20;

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

  /// Reset singleton instance (for testing only)
  @visibleForTesting
  static void resetInstance() {
    _instance = null;
  }

  /// Headers for RPL_SERVER requests (includes X-App-Version)
  static Map<String, String> _headers() {
    final headers = <String, String>{
      HttpHeaders.contentTypeHeader: 'application/json; charset=utf-8',
    };
    final appVersion = I<Settings>().appVersion;
    if (appVersion != null) {
      headers['X-App-Version'] = appVersion;
    }
    return headers;
  }

  Future<List<Collection>> fetchCollections(Query query,
      {offset = 0, Account? account}) async {
    final params = {
      'search': query.search,
      'language': query.language,
      'ordering': _ordering(query.order),
      'limit': _fetchLimit.toString(),
      'offset': offset.toString()
    };
    if (query.importedOnly && account != null) {
      params['imported_by'] = account.id.toString();
    }
    final uri = await replicationUri('/v1/collections/', params);
    final response = await httpClient.get(uri, headers: _headers());
    if (response.statusCode == 200) {
      final body = json.decode(response.body);
      return Batch.fromJson(body).results;
    }
    throw FetchException(response.statusCode, 'Error fetching collections');
  }

  Future<Collection> fetchCollection(int id) async {
    final uri = await replicationUri('/v1/collections/${id.toString()}/');
    final response = await httpClient.get(uri, headers: _headers()).timeout(TimeoutConstants.networkTimeout);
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

  /// Fetch campaign metrics for a collection.
  ///
  /// Returns [MetricsResponse] with metrics data (flat structure).
  /// Returns null if collection has no subscribers (HTTP 204).
  ///
  /// Throws [FetchException] if the HTTP request fails.
  Future<MetricsResponse?> fetchMetrics(int id) async {
    final uri = await replicationUri('/v1/collections/${id.toString()}/metrics/');
    final response = await httpClient.get(uri, headers: _headers()).timeout(TimeoutConstants.networkTimeout);

    if (response.statusCode == 204) {
      // No subscribers - return null
      return null;
    }

    if (response.statusCode == 200) {
      final body = json.decode(response.body);
      // Parse flat structure - metrics are at top level
      return MetricsResponse.fromJson(body);
    }

    throw FetchException(
        response.statusCode, 'Error fetching metrics for collection with id: $id');
  }

  /// Batch check collection metadata timestamps.
  ///
  /// Returns Map<deckId, metadata> where metadata contains {"modified": timestamp}.
  /// The nested structure allows the backend to add future properties without
  /// breaking existing clients.
  ///
  /// Example response:
  /// ```json
  /// {
  ///   "123": {"modified": 1234567890},
  ///   "456": {"modified": 9876543210}
  /// }
  /// ```
  ///
  /// Throws [Exception] if more than 100 deck IDs are provided.
  /// Throws [FetchException] if the HTTP request fails.
  Future<Map<String, Map<String, dynamic>>> getMetadata(
      List<int> deckIds) async {
    if (deckIds.isEmpty) return {};
    if (deckIds.length > 100) {
      throw Exception('Max 100 deck IDs allowed');
    }

    final uri = await replicationUri('/v1/collections/metadata/');
    final response = await httpClient.post(
      uri,
      headers: _headers(),
      body: json.encode({'deck_ids': deckIds}),
    ).timeout(TimeoutConstants.networkTimeout);

    if (response.statusCode == 200) {
      final Map<String, dynamic> body = json.decode(response.body);
      // Response format: {"123": {"modified": 1234567890}, "456": {"modified": 9876543210}}
      return body.map(
          (key, value) => MapEntry(key, value as Map<String, dynamic>));
    }

    throw FetchException(
        response.statusCode, 'Error fetching collection metadata');
  }

  bool hasReachedMax(int collectionsCount) => collectionsCount < _fetchLimit;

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
