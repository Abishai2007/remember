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
    if (_instance == null) {
      _instance = AuthService._internal(authBloc);
    }
    return _instance;
  }

  AuthService._internal(this.authBloc);

  Future<http.Response> call(HttpCallback request) async {
    if (authBloc.state is LoginSuccess) {
      // final client = http.Client();
      // try {
      var response = await request(
          _headers(accessToken: (authBloc.state as LoginSuccess).accessToken));
      if (response.statusCode == 403) {
        String accessToken = await _refreshToken();
        response = await request(_headers(accessToken: accessToken));
      }
/*    } finally {
      client.close();
    }*/
      return response;
    }
  }

  Future<AuthState> login() async {
    var credentials =
        jsonEncode({'email': 'test@remem.me', 'password': 'r3m3m.m3'});
    var response = await http.post(
        Uri.http(REPLICATION_SERVER, '/api/access/token/'),
        body: credentials,
        headers: _headers());
    var accessToken = jsonDecode(response.body)['access'];
    var refreshToken = jsonDecode(response.body)['refresh'];
    return LoginSuccess(accessToken: accessToken, refreshToken: refreshToken);
  }

  Map<String, String> _headers({String accessToken} /*http.Client client*/) {
    final headers = {
      HttpHeaders.contentTypeHeader: 'application/json; charset=utf-8'
    };
    if (authBloc.state is LoginSuccess) {
      var token = (authBloc.state as LoginSuccess).accessToken;
      headers[HttpHeaders.authorizationHeader] = 'Bearer $token';
    }
    return headers;
  }

  Future<String> _refreshToken(/*http.Client client*/) async {
    final headers = {HttpHeaders.contentTypeHeader: 'application/json'};
    var token = await Settings().load(Settings.REFRESH_TOKEN);
    var body = jsonEncode({'refresh': token});
    var response = await http.post(
        Uri.http(REPLICATION_SERVER, '/api/access/refresh/'),
        body: body,
        headers: headers);
    token = jsonDecode(response.body)['access'];
    await Settings().save(Settings.ACCESS_TOKEN, token);
    return token;
  }
}
