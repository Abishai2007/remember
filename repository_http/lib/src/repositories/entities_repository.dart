import 'dart:convert';
import 'dart:io';

import 'package:repository_core/repository_core.dart';
import 'package:repository_hive/repository_hive.dart';
import 'package:http/http.dart' as http;

abstract class EntitiesRepositoryHttp<T extends Entity>
    implements EntitiesRepository<T> {
  final url = '192.168.1.11:8000';
  // final url = '192.168.43.247:8000';
  //final url = '127.0.0.1:8000';
  final String path;
  final delay = const Duration(milliseconds: 3000);

  EntitiesRepositoryHttp(this.path);

  @override
  Future<List<T>> load({int account}) async {
    // final client = http.Client();
    // try {
    var response = await _getList(account: account);
    if (response.statusCode == 403) {
      await _refreshToken();
      response = await _getList(account: account);
    }
/*    } finally {
      client.close();
    }*/
    return parseList(jsonDecode(utf8.decode(response.body.codeUnits)));
  }

  Future<http.Response> _getList({ int account }) async {
    final headers = await _headers();
    final uri = Uri.http(url, '/api/$path', {'account': account.toString()});
    final response = await http.get(uri, headers: headers);
    print('Response status: ${response.statusCode}');
    print('Response body: ${response.body}');
    return response;
  }


  @override
  Future<T> read(int id) async {
    // final client = http.Client();
    // try {
    var response = await _getItem(id);
    if (response.statusCode == 403) {
      await _refreshToken();
      response = await _getItem(id);
    }
/*    } finally {
      client.close();
    }*/
    return parseItem(jsonDecode(utf8.decode(response.body.codeUnits)));
  }


  Future<http.Response> _getItem(int id) async {
    final headers = await _headers();
    final response = await http.get(Uri.http(url, '/api/$path$id/'), headers: headers);
    print('Response status: ${response.statusCode}');
    print('Response body: ${response.body}');
    return response;
  }


  @override
  Future save(List<T> entities) async {
    // todo: keep connection alive
    // final client = http.Client();
    // try {
    var response = await _patchList(entities);
    if (response.statusCode == 403) {
      await _refreshToken();
      response = await _patchList(entities);
    }
/*    } finally {
      client.close();
    }*/
  }


  Future _patchList(List<T> entities) async {
    http.Response response;
    for (final entity in entities) {
      response = await _patchItem(entity);
      if (response.statusCode != 200) break;
    }
    return response;
  }


  @override
  Future update(T entity) async {
    // todo: keep connection alive
    // final client = http.Client();
    // try {
    var response = await _patchItem(entity);
    if (response.statusCode == 403) {
      await _refreshToken();
      response = await _patchItem(entity);
    }
/*    } finally {
      client.close();
    }*/
  }

  @override
  Future create(T entity) async {
    // todo: keep connection alive
    // final client = http.Client();
    // try {
    var response = await _patchItem(entity);
    if (response.statusCode == 403) {
      await _refreshToken();
      response = await _postItem(entity);
    }
/*    } finally {
      client.close();
    }*/
  }


  Future _postItem(T entity) async {
    final headers = await _headers();
    final response = await http.post(Uri.http(url, '/api/$path'),
        body: jsonEncode(entity.toJson()), headers: headers);
    print('Response status: ${response.statusCode}');
    print('Response body: ${response.body}');
    return response;
  }


  Future _patchItem(T entity) async {
    final headers = await _headers();
    final response = await http.patch(Uri.http(url, '/api/$path${entity.id}/'),
        body: jsonEncode(entity.toJson()), headers: headers);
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

  Future<Map<String, String>> _headers(/*http.Client client*/) async {
    final headers = {
      HttpHeaders.contentTypeHeader: 'application/json; charset=utf-8'
    };
    var token = await Settings().load(Settings.ACCESS_TOKEN);
    if (token == null) {
      var credentials =
          jsonEncode({'email': 'test@remem.me', 'password': 'r3m3m.m3'});
      var response = await http.post(Uri.http(url, '/api/access/token/'),
          body: credentials, headers: headers);
      token = jsonDecode(response.body)['access'];
      Settings().save(Settings.ACCESS_TOKEN, token);
      Settings().save(Settings.REFRESH_TOKEN, jsonDecode(response.body)['refresh']);
    }
    headers[HttpHeaders.authorizationHeader] = 'Bearer $token';
    return headers;
  }

  Future<void> _refreshToken(/*http.Client client*/) async {
    final headers = {HttpHeaders.contentTypeHeader: 'application/json'};
    var token = await Settings().load(Settings.REFRESH_TOKEN);
    var body = jsonEncode({'refresh': token});
    var response =
        await http.post(Uri.http(url, '/api/access/refresh/'), body: body, headers: headers);
    token = jsonDecode(response.body)['access'];
    await Settings().save(Settings.ACCESS_TOKEN, token);
  }
}
