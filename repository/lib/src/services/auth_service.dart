import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:http/http.dart' as http;
import 'package:app_core/app_core.dart';
import 'package:http/http.dart';
import 'package:logging/logging.dart';

import '../../repository.dart';

typedef HttpCallback = Future<http.Response?> Function(Map<String, String>);

class AuthService {
  static AuthService? _instance;
  static final _log = Logger('AuthService');
  static const _maxRetries = 3;
  static const _baseDelayMs = 1000; // Base for exponential backoff (actual delays: 2s, 4s, 8s)

  late AuthBloc _authBloc;

  factory AuthService() {
    _instance ??= AuthService._internal();
    return _instance!;
  }

  /// Reset singleton instance for testing purposes only
  @visibleForTesting
  static void resetInstance() {
    _instance = null;
  }

  AuthService._internal() {
    _authBloc = I<AuthBloc>();
  }

  Future<http.Response> call(HttpCallback request) async {
    if(!I.isRegistered<L10n>()) await L10n.initialized;
    if (_authBloc.state is AccessRemote) {
      http.Response? response;
      int retryCount = 0;
      try {
        response = await request(
            headers(accessToken: (_authBloc.state as AccessRemote).accessToken));

        // Handle 403 with token refresh (once, before any rate-limit retries)
        if (response!.statusCode == 403) {
          String? accessToken = await _refreshAccessToken();
          if (accessToken != null) {
            response = await request(headers(accessToken: accessToken));
          } else {
            _authBloc.add(Revoked()); // todo: clear replication data
            throw MessageException({
              'messages': [L10n.current.t8('User.loggedOut.summary')]
            });
          }
        }

        // Handle 429 (rate limited) with exponential backoff.
        // Note: If a retry returns 403, we intentionally don't retry token refresh -
        // this avoids potential loops and surfaces the underlying auth issue.
        while (response!.statusCode == 429 && retryCount < _maxRetries) {
          retryCount++;

          // Prefer server's Retry-After header if present (capped at 60s)
          Duration delay;
          final retryAfter = response.headers['retry-after'];
          if (retryAfter != null) {
            final seconds = int.tryParse(retryAfter);
            if (seconds != null && seconds > 0 && seconds <= 60) {
              delay = Duration(seconds: seconds);
            } else {
              delay = Duration(milliseconds: _baseDelayMs * (1 << retryCount));
            }
          } else {
            delay = Duration(milliseconds: _baseDelayMs * (1 << retryCount)); // 2s, 4s, 8s
          }

          _log.fine('Rate limited, retry $retryCount after ${delay.inSeconds}s');
          await Future.delayed(delay);

          // Guard against auth state changes during backoff (e.g., user logged out)
          if (_authBloc.state is! AccessRemote) {
            throw MessageException({
              'messages': [L10n.current.t8('User.login.required')]
            });
          }

          response = await request(
              headers(accessToken: (_authBloc.state as AccessRemote).accessToken));
        }

        if (response.statusCode >= 500) {
          throw MessageException({
            'messages': [L10n.current.t8('Server.error.summary')]
          });
        } else if (response.statusCode >= 300) {
          throw MessageException(AuthService.parseMessages(response));
        }
      } on SocketException {
        throw MessageException({
          'messages': [L10n.current.t8('Connection.error.title')]
        });
      } on http.ClientException {
        throw MessageException({
          'messages': [L10n.current.t8('Connection.error.title')]
        });
      }
      return response;
    } else {
      throw MessageException({
        'messages': [L10n.current.t8('User.login.required')]
      });
    }
  }

  Future<String?> _refreshAccessToken(/*http.Client client*/) async {
    if (_authBloc.state is! AccessRemote) return null; // RETURN
    var refreshToken = (_authBloc.state as AccessRemote).refreshToken;
    var body = jsonEncode({'refresh': refreshToken});
    var response = await http.post(await replicationUri('/v1/access/refresh/'),
        body: body, headers: headers());
    if (response.statusCode == 200) {
      var accessToken = jsonDecode(response.body)['access'];
      refreshToken = jsonDecode(response.body)['refresh'];
      _authBloc.add(AuthTokenRefreshed(
          accessToken: accessToken, refreshToken: refreshToken));
      return accessToken;
    } else {
      return null;
    }
  }

  static Map<String, String> headers(
      {String? accessToken} /*http.Client client*/) {
    final headers = <String, String>{
      // see https://www.django-rest-framework.org/api-guide/versioning/
      // HttpHeaders.acceptHeader: 'application/json; version=v1',
      HttpHeaders.acceptLanguageHeader: L10n.current.locale.toLanguageTag(),
      HttpHeaders.contentTypeHeader: 'application/json; charset=utf-8',
    };
    final appVersion = I<Settings>().appVersion;
    if (appVersion != null) {
      headers['X-App-Version'] = appVersion;
    }
    if (accessToken != null) {
      headers[HttpHeaders.authorizationHeader] = 'Bearer $accessToken';
    }
    return headers;
  }

  static Map<String, List<String>> parseMessages(Response response) {
    final obj = json.decode(response.body);
    final Map<String, List<String>> result = <String, List<String>>{};
    for (var key in obj.keys) {
      if (key == 'detail') {
        // simplejwt error message format
        result['messages'] = [obj[key]];
        break;
      } else if (obj[key] is Iterable) {
        Iterable list = obj[key];
        result[key] = list.map((msg) => msg.toString()).toList();
      }
    }
    return result;
  }
}
