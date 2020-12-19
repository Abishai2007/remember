import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:repository_hive/repository_hive.dart';

import '../../repository_http.dart';
import '../const.dart';

typedef HttpCallback = Future<http.Response> Function(Map<String, String>);

class AuthService {
  static AuthService _instance;
  final AuthBloc authBloc;

  factory AuthService(AuthBloc authBloc) {
    if(_instance == null) {
      _instance = AuthService._internal(authBloc);
    }
    return _instance;
  }

  AuthService._internal(this.authBloc);


  Future<http.Response> call(HttpCallback httpCall) async {
    // final client = http.Client();
    // try {
    var response = await httpCall(await _headers());
    if (response.statusCode == 403) {
      await _refreshToken();
      response = await httpCall(await _headers());
    }
/*    } finally {
      client.close();
    }*/
    return response;
  }


  Future<Map<String, String>> _headers(/*http.Client client*/) async {
    final headers = {
      HttpHeaders.contentTypeHeader: 'application/json; charset=utf-8'
    };
    var token = await Settings().load(Settings.ACCESS_TOKEN);
    if (token == null) {
      var credentials =
      jsonEncode({'email': 'test@remem.me', 'password': 'r3m3m.m3'});
      var response = await http.post(Uri.http(REPLICATION_SERVER, '/api/access/token/'),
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
    await http.post(Uri.http(REPLICATION_SERVER, '/api/access/refresh/'), body: body, headers: headers);
    token = jsonDecode(response.body)['access'];
    await Settings().save(Settings.ACCESS_TOKEN, token);
  }


}