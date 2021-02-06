import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:repository_core/repository_core.dart';
import 'package:repository_http/src/const.dart';

import '../../repository_http.dart';

abstract class EntitiesRepositoryHttp<T extends Entity>
    implements EntitiesRepository<T> {
  final String path;
  final AuthService authService;

  EntitiesRepositoryHttp(this.path, {@required this.authService});

  @override
  Future<List<T>> load({int account}) async {
    final response =
        await authService.call((headers) => _getList(account, headers));
    return parseList(jsonDecode(utf8.decode(response.body.codeUnits)));
  }

  Future<http.Response> _getList(
      int account, Map<String, String> headers) async {
    final uri = Uri.https(
        REPLICATION_SERVER, '/api/$path', account != null ? {'account': account.toString()} : null);
    final response = await http.get(uri, headers: headers);
    print('Response status: ${response.statusCode}');
    print('Response body: ${response.body}');
    return response;
  }


  @override
  Future<T> read(int id) async {
    final response = await authService.call((headers) => _getItem(id, headers));
    return parseItem(jsonDecode(utf8.decode(response.body.codeUnits)));
  }


  Future<http.Response> _getItem(int id, Map<String, String> headers) async {
    final response = await http
        .get(Uri.https(REPLICATION_SERVER, '/api/$path$id/'), headers: headers);
    print('Response status: ${response.statusCode}');
    print('Response body: ${response.body}');
    return response;
  }


  @override
  Future save(List<T> entities) async {
    final response = await authService.call((headers) => _patchList(entities, headers));
  }

  Future<http.Response> _patchList(List<T> entities, Map<String, String> headers) async {
    http.Response response;
    for (final entity in entities) {
      response = await _patchItem(entity, headers);
      if (response.statusCode != 200) break;
    }
    return response;
  }


  @override
  Future update(T entity) async {
    final response = await authService.call((headers) => _patchItem(entity, headers));
  }


  @override
  Future create(T entity) async {
    final response = await authService.call((headers) => _postItem(entity, headers));
  }


  Future<http.Response> _postItem(T entity, Map<String, String> headers) async {
    final response = await http.post(Uri.https(REPLICATION_SERVER, '/api/$path'),
        body: jsonEncode(entity.toJson()), headers: headers);
    print('Response status: ${response.statusCode}');
    print('Response body: ${response.body}');
    return response;
  }


  Future<http.Response> _patchItem(T entity, Map<String, String> headers) async {
    final response = await http.patch(
        Uri.https(REPLICATION_SERVER, '/api/$path${entity.id}/'),
        body: jsonEncode(entity.toJson()),
        headers: headers);
    print('Response status: ${response.statusCode}');
    print('Response body: ${response.body}');
    return response;
  }


  List<T> sample() {
    return [];
  }


  List<T> parseList(List<dynamic> items) {
    return items.map((item) => parseItem(item as Map<String, Object>)).toList();
  }


  T parseItem(Map<String, Object> json);
}
