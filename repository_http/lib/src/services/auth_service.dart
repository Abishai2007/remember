import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:message_core/message_core.dart';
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
      http.Response response;
      try {
        response = await request(_headers(
            accessToken: (authBloc.state as LoginSuccess).accessToken));
        if (response.statusCode == 403) {
          String accessToken = await _refreshAccessToken();
          if (accessToken != null) {
            response = await request(_headers(accessToken: accessToken));
          } else {
            authBloc.add(LoggedOut());
          }
        }
        if (response.statusCode >= 300) {
          MessageService().warn(
              '${response.request.url} -> ${response.statusCode} ${response.reasonPhrase}: ${response.body}');
          throw MessageException(AuthService.parseMessages(jsonDecode(response.body)));
        }
      } on SocketException catch (e) {
        MessageService().warn(L10n.current.t8('Connection.error') + ' (${e.runtimeType}: $e)');
        throw MessageException({ 'messages': [L10n.current.t8('Connection.error')]});
      } on http.ClientException catch (e) {
        MessageService().warn(L10n.current.t8('Connection.error') + ' (${e.runtimeType}: $e)');
        throw MessageException({ 'messages': [L10n.current.t8('Connection.error')]});
      }
/*    } finally {
      client.close();
    }*/
      return response;
    }
  }

  /// Sends email always as lowercase
  Future<AuthState> register({
    @required String email,
    @required String password,
  }) async {
    final credentials =
        jsonEncode({'email': email.toLowerCase(), 'password': password});
    try {
      final response = await http.post(
          Uri.https(REPLICATION_SERVER, '/v1/access/register/'),
          body: credentials,
          headers: _headers());
      if ([201].contains(response.statusCode)) {
        return RegisterSuccess(parseMessages(jsonDecode(response.body)),
            {'email': email, 'password': password});
      } else {
        var messages = {
          'messages': ['The server responded with an error.']
        }; // todo: t8
        if (response.statusCode < 500)
          messages = parseMessages(jsonDecode(response.body));
        return RegisterFailure(
            messages, {'email': email, 'password': password});
      }
    } on Exception catch (e) {
      var messages = {
        'messages': [L10n.current.t8('Connection.error') + ' (${e.runtimeType}: $e)']
      };
      MessageService().warn(messages['messages'].first);
      return RegisterFailure(
          messages, {'email': email, 'password': password});
    }
  }

  /// Sends email always as lowercase
  Future<AuthState> login({
    @required String email,
    @required String password,
  }) async {
    final credentials =
        jsonEncode({'email': email.toLowerCase(), 'password': password});
    try {
      final response = await http.post(
          Uri.https(REPLICATION_SERVER, '/v1/access/token/'),
          body: credentials,
          headers: _headers());
      if ([200].contains(response.statusCode)) {
        final accessToken = jsonDecode(response.body)['access'];
        final refreshToken = jsonDecode(response.body)['refresh'];
        return LoginSuccess(
            accessToken: accessToken, refreshToken: refreshToken);
      } else {
        var messages = {
          'messages': ['The server responded with an error.']
        }; // todo: t8
        if (response.statusCode < 500)
          messages = parseMessages(jsonDecode(response.body));
        return LoginFailure(messages, {'email': email, 'password': password});
      }
    } on Exception catch (e) {
      var messages = {
        'messages': [L10n.current.t8('Connection.error') + ' (${e.runtimeType}: $e)']
      };
      MessageService().warn(messages['messages'].first);
      return LoginFailure(
          messages, {'email': email, 'password': password});
    }
  }

  Map<String, String> _headers({String accessToken} /*http.Client client*/) {
    final headers = <String, String>{
      // see https://www.django-rest-framework.org/api-guide/versioning/
      // HttpHeaders.acceptHeader: 'application/json; version=v1',
      HttpHeaders.acceptLanguageHeader: L10n.current.locale.toLanguageTag(),
      HttpHeaders.contentTypeHeader: 'application/json; charset=utf-8'
    };
    if (accessToken != null) {
      headers[HttpHeaders.authorizationHeader] = 'Bearer $accessToken';
    }
    return headers;
  }

  Future<String> _refreshAccessToken(/*http.Client client*/) async {
    var accessToken = await Settings().load(Settings.REFRESH_TOKEN);
    var body = jsonEncode({'refresh': accessToken});
    var response = await http.post(
        Uri.https(REPLICATION_SERVER, '/v1/access/refresh/'),
        body: body,
        headers: _headers());
    if (response.statusCode == 200) {
      accessToken = jsonDecode(response.body)['access'];
      authBloc.add(AuthTokenRefreshed(accessToken));
      return accessToken;
    } else {
      MessageService().warn(
          '${response.request.url} -> ${response.statusCode} ${response.reasonPhrase}: ${response.body}');
      return null;
    }
  }

  static Map<String, List<String>> parseMessages(Map<String, dynamic> json) {
    final result = <String, List<String>>{};
    for(var key in json.keys) {
      if(key == 'detail') {  // simplejwt error message format
        result['messages'] = [json[key]];
        break;
      } else if(json[key] is Iterable) {
        Iterable list = json[key];
        result[key] = list.map((msg) => msg.toString()).toList();
      }
    }
    return result;
  }
}
