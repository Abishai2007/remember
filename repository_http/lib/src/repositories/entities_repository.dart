import 'dart:convert';
import 'dart:io';

import 'package:repository_core/repository_core.dart';
import 'package:repository_hive/repository_hive.dart';
import 'package:http/http.dart' as http;

abstract class EntitiesRepositoryHttp<T extends Entity>
    implements EntitiesRepository<T> {
  final url = 'http://192.168.1.11:8000/api/';
  final String path;
  final delay = const Duration(milliseconds: 3000);

  EntitiesRepositoryHttp(this.path);

  @override
  Future<List<T>> load() async {
    var response = await http.get(url + path, headers: await _headers());
    print('Response status: ${response.statusCode}');
    print('Response body: ${response.body}');
    if(response.statusCode == 403) {
      await _refreshToken();
      response = await http.get(url + path, headers: await _headers());
      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');
    }
    return parseList(jsonDecode(utf8.decode(response.body.codeUnits)));
  }


  @override
  Future<bool> save(List<T> entities) async {
    return Future.value(true);
  }


  List<T> sample() {
    return [];
  }


  List<T> parseList(List<dynamic> items) {
    return items.map((item) => parseItem(item as Map<String, Object>)).toList();
  }


  T parseItem(Map<String, Object> json);


  Future<Map<String, String>> _headers() async {
    final headers = {HttpHeaders.contentTypeHeader: 'application/json; charset=utf-8'};
    var token = await Settings().load('access_token');
    if (token == null) {
      var credentials =
          jsonEncode({'email': 'test@remem.me', 'password': 'r3m3m.m3'});
      var response = await http.post(url + 'access/token/',
          body: credentials, headers: headers);
      token = jsonDecode(response.body)['access'];
      Settings().save('access_token', token);
      Settings().save('refresh_token', jsonDecode(response.body)['refresh']);
    }
    headers[HttpHeaders.authorizationHeader] = 'Bearer $token';
    return headers;
  }


  Future<void> _refreshToken() async {
    final headers = {HttpHeaders.contentTypeHeader: 'application/json'};
    var token = await Settings().load('refresh_token');
    var body = jsonEncode({'refresh': token});
    var response =
        await http.post(url + 'access/refresh/', body: body, headers: headers);
    token = jsonDecode(response.body)['access'];
    await Settings().save('access_token', token);
  }
}
