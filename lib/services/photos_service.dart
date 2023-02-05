import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:app_core/app_core.dart';
import 'package:remem_me/models/photos/photos.dart';
import 'package:repository/repository.dart';

const _fetchBatchLimit = 6;
const _totalFetchLimit = 48;

class PhotosService {
  static PhotosService? _instance;
  late http.Client httpClient;

  factory PhotosService() {
    _instance ??= PhotosService._internal();
    return _instance!;
  }
  PhotosService._internal() {
    httpClient = di.get<http.Client>();
  }

  Future<PhotoBatch> fetchRandomPhotos() async {
    final uri =
        await uriFromAddress(Settings.IMAGE_SERVER, '/unsplash/photos/random', {
      'content_filter': 'high',
      'count': _fetchBatchLimit.toString(),
      'utm_source': 'remember_me',
      'utm_medium': 'referral'
    });
    debugPrint('fetchRandomPhotos: $uri');
    final response = await http.get(uri);
    if (response.statusCode == 200) {
      final items = json.decode(response.body) as List<dynamic>;
      return PhotoBatch(
          photos: items.map((item) => Photo.fromJson(item)).toList());
    }
    debugPrint('Random photos response status: ${response.statusCode}');
    debugPrint(
        'Response body: ${response.body.substring(0, min(response.body.length, 100))}');
    throw Exception('error fetching random photos');
  }

  Future<PhotoBatch> fetchPhotos(Query query, {page = 1}) async {
    try {
      final PhotoBatch batch;
      if (query.search == null) {
        batch = await fetchRandomPhotos();
      } else {
        batch = await fetchSearchPhotos(query, page: page);
      }
      return batch;
    } on Exception {
      throw Exception('error fetching photos');
    }
  }

  Future<PhotoBatch> fetchSearchPhotos(Query query, {page = 1}) async {
    final uri =
        await uriFromAddress(Settings.IMAGE_SERVER, '/unsplash/search/photos', {
      'query': query.search, 'per_page': _fetchBatchLimit.toString(),
      // todo: allow zh-TW
      // see https://unsplash.com/documentation#supported-languages
      'lang': query.language, 'page': page.toString(),
      'utm_source': 'remember_me',
      'utm_medium': 'referral'
    });
    debugPrint('fetchSearchPhotos: $uri');
    final response = await http.get(uri);
    if (response.statusCode == 200) {
      final items = json.decode(response.body)['results'] as List<dynamic>;
      final total = json.decode(response.body)['total'] as int;
      final totalPages = json.decode(response.body)['total_pages'] as int;
      return PhotoBatch(
          photos: items.map((item) => Photo.fromJson(item)).toList(),
          total: total,
          totalPages: totalPages);
    }
    debugPrint('Search photos response status: ${response.statusCode}');
    debugPrint(
        'Response body: ${response.body.substring(0, min(response.body.length, 100))}');
    throw Exception('error fetching search photos');
  }

  bool hasReachedMax(int photosCount) => photosCount >= _totalFetchLimit;
}
