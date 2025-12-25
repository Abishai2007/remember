import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:logging/logging.dart';
import 'package:app_core/app_core.dart';
import 'package:remem_me/models/photos/photos.dart';
import 'package:repository/repository.dart';

import '../blocs/blocs.dart';

const _batchSize = 20;

class PhotosService {
  static final _log = Logger('PhotosService');
  static PhotosService? _instance;
  late http.Client httpClient;

  factory PhotosService() {
    _instance ??= PhotosService._internal();
    return _instance!;
  }

  PhotosService._internal() {
    httpClient = I<http.Client>();
  }

  Future<PhotoBatch> fetchPhotos(String? search, {offset = 0}) async {
    try {
      return search == null
          ? await fetchRandomPhotos()
          : await fetchSearchPhotos(search, offset: offset);
    } on Exception {
      throw Exception('error fetching photos');
    }
  }

  Future<PhotoBatch> fetchRandomPhotos() async {
    try {
      return await InitializationHelper.withRetry(
        _performFetchRandomPhotos,
        'Random photos fetch',
        timeout: TimeoutConstants.imageTimeout,
      );
    } catch (e) {
      _log.info('Random photos fetch failed, returning empty batch: $e');
      return PhotoBatch([], total: 0); // Empty photo batch on failure
    }
  }
  
  Future<PhotoBatch> _performFetchRandomPhotos() async {
    final uri =
        await uriFromAddress(Settings.IMAGE_SERVER, '/unsplash/photos/random', {
      'content_filter': 'high',
      'count': _batchSize.toString(),
      'utm_source': 'remember_me',
      'utm_medium': 'referral'
    });
    debugPrint('fetchRandomPhotos: $uri');
    final response = await httpClient.get(uri);
    if (response.statusCode == 200) {
      final items = json.decode(response.body) as List<dynamic>;
      return PhotoBatch(items.map((item) => Photo.fromJson(item)).toList());
    }
    debugPrint('Random photos response status: ${response.statusCode}');
    debugPrint(
        'Response body: ${response.body.substring(0, min(response.body.length, 100))}');
    throw Exception('error fetching random photos');
  }

  Future<PhotoBatch> fetchSearchPhotos(String search, {int offset = 0}) async {
    try {
      return await InitializationHelper.withRetry(
        () => _performFetchSearchPhotos(search, offset),
        'Search photos fetch',
        timeout: TimeoutConstants.imageTimeout,
      );
    } catch (e) {
      _log.info('Search photos fetch failed, returning empty batch: $e');
      return PhotoBatch([], total: 0); // Empty search results on failure
    }
  }
  
  Future<PhotoBatch> _performFetchSearchPhotos(String search, int offset) async {
    final uri =
        await uriFromAddress(Settings.IMAGE_SERVER, '/unsplash/search/photos', {
      'query': search,
      'content_filter': 'high',
      'per_page': _batchSize.toString(),
      // todo: allow zh-TW
      // see https://unsplash.com/documentation#supported-languages
      'lang': _currentLanguage(),
      'page': (offset ~/ _batchSize + 1).toString(),
      'utm_source': 'remember_me',
      'utm_medium': 'referral'
    });
    debugPrint('fetchSearchPhotos: $uri');
    final response = await httpClient.get(uri);
    if (response.statusCode == 200) {
      return PhotoBatch.fromJson(json.decode(response.body));
    }
    debugPrint('Search photos response status: ${response.statusCode}');
    debugPrint(
        'Response body: ${response.body.substring(0, min(response.body.length, 100))}');
    throw Exception('error fetching search photos');
  }

  bool hasReachedMax(int currentSize, [int? totalSize]) =>
      currentSize >= (totalSize ?? 20);

  String _currentLanguage() {
    return I<CurrentAccount>().state?.language != null
        ? I<CurrentAccount>().state!.language.languageCode
        : L10n.current.locale.languageCode;
  }
}
