import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart' show kIsWeb, visibleForTesting;
import 'package:http/http.dart' as http;
import 'package:app_core/app_core.dart';
import 'package:http/http.dart';
import 'package:logging/logging.dart';

import '../../repository.dart';

typedef HttpCallback = Future<http.Response?> Function(Map<String, String>);

class AuthService {
  static final _log = Logger('AuthService');
  static const _maxRetries = 3;
  static const _baseDelayMs = 1000; // Base for exponential backoff (actual delays: 2s, 4s, 8s)
  static const _proactiveRefreshHours = 4; // Refresh token 4h before expiration

  late AuthBloc _authBloc;
  Completer<String?>? _refreshCompleter;
  DateTime? _refreshBlockedUntil;

  // Local token state updated synchronously on refresh, avoiding the race
  // condition where bloc.add() hasn't propagated yet but we need the new
  // tokens immediately (for the current request, or for a second refresh
  // when ROTATE_REFRESH_TOKENS is enabled and the old token is blacklisted).
  String? _latestAccessToken;
  String? _latestRefreshToken;

  /// Override kIsWeb for testing purposes only
  @visibleForTesting
  static bool? isWebOverride;

  bool get _isWeb => isWebOverride ?? kIsWeb;

  /// Most recent access token: local cache (set synchronously on refresh)
  /// with fallback to bloc state. All call sites guard with `is AccessRemote`.
  String get _accessToken =>
      _latestAccessToken ?? (_authBloc.state as AccessRemote).accessToken;

  String get _refreshToken =>
      _latestRefreshToken ?? (_authBloc.state as AccessRemote).refreshToken;

  AuthService() {
    _authBloc = I<AuthBloc>();
  }

  Future<http.Response> call(HttpCallback request) async {
    if(!I.isRegistered<L10n>()) await L10n.initialized;
    if (_authBloc.state is AccessRemote) {
      // Proactively refresh token if expiring soon (avoids 403 + retry round-trip)
      await _proactiveRefreshIfNeeded();

      http.Response? response;
      int retryCount = 0;
      try {
        response = await request(headers(accessToken: _accessToken));

        // Handle 403 with token refresh (once, before any rate-limit retries)
        // 401 alternative added in 6.8.0 for future server migration
        if (response!.statusCode == 403 || response.statusCode == 401) {
          String? accessToken = await _refreshAccessToken();
          if (accessToken != null) {
            response = await request(headers(accessToken: accessToken));
            // If retry also returns 403, the account has a persistent auth issue
            // (e.g., deactivated, deleted, or permissions revoked)
            if (response!.statusCode == 403 || response.statusCode == 401) {
              _log.warning('Persistent 403 after token refresh - auth suspended');
              _failAuth('User.accessIssue.summary');
            }
          } else {
            // Token refresh failed
            _log.warning('Token refresh failed - auth suspended');
            _failAuth('User.accessExpired.summary');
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

          response = await request(headers(accessToken: _accessToken));
        }

        if (response.statusCode >= 500) {
          throw MessageException({
            'messages': [L10n.current.t8('Server.error.summary')]
          });
        } else if (response.statusCode == 404) {
          throw NotFoundException('Entity');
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

  /// Proactively refresh token if it expires within [_proactiveRefreshHours].
  /// This eliminates 403s from expired tokens, reducing alert noise.
  Future<void> _proactiveRefreshIfNeeded() async {
    if (_authBloc.state is! AccessRemote) return;

    final expiration = _parseTokenExpiration(_accessToken);
    if (expiration == null) return;

    final timeUntilExpiry = expiration.difference(clock.now());
    if (timeUntilExpiry < const Duration(hours: _proactiveRefreshHours)) {
      _log.fine('Token expires in ${timeUntilExpiry.inMinutes}min, refreshing proactively');
      try {
        await _refreshAccessToken();
      } on SocketException catch (e) {
        _log.fine('Proactive refresh failed (will retry on 403): $e');
      } on http.ClientException catch (e) {
        _log.fine('Proactive refresh failed (will retry on 403): $e');
      } catch (e) {
        _log.fine('Proactive refresh failed (will retry on 403): $e');
      }
    }
  }

  /// Parse JWT expiration (exp claim) from token. Returns null if parsing fails.
  DateTime? _parseTokenExpiration(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;

      // Decode payload (second part)
      var payload = parts[1];
      // Add padding for base64
      payload = base64.normalize(payload);
      final decoded = jsonDecode(utf8.decode(base64Url.decode(payload)));

      final exp = decoded['exp'];
      if (exp is int) {
        return DateTime.fromMillisecondsSinceEpoch(exp * 1000);
      }
      return null;
    } catch (e) {
      _log.fine('Failed to parse token expiration: $e');
      return null;
    }
  }

  Future<String?> _refreshAccessToken() async {
    // Check if refresh is blocked (e.g., from recent 429 throttle)
    if (_refreshBlockedUntil != null && clock.now().isBefore(_refreshBlockedUntil!)) {
      _log.fine('Token refresh blocked until $_refreshBlockedUntil');
      return null;
    }

    // If a refresh is already in progress, await its result
    if (_refreshCompleter != null) {
      _log.fine('Token refresh already in progress, awaiting result');
      return _refreshCompleter!.future;
    }

    if (_authBloc.state is! AccessRemote) return null;

    // Create completer to coordinate concurrent callers
    _refreshCompleter = Completer<String?>();
    // Prevent unhandled async error when no concurrent caller awaits the future
    _refreshCompleter!.future.ignore();

    try {
      var body = jsonEncode({'refresh': _refreshToken});
      final uri = await replicationUri('/v1/access/refresh/');
      assert(I.isRegistered<http.Client>(),
          'http.Client must be registered before token refresh');
      final httpClient = I<http.Client>();
      final response = await httpClient.post(uri, body: body, headers: headers());
      if (response.statusCode == 200) {
        _refreshBlockedUntil = null;
        var accessToken = jsonDecode(response.body)['access'];
        var refreshToken = jsonDecode(response.body)['refresh'];
        // Update local state immediately so concurrent/subsequent calls
        // use the new tokens without waiting for the async bloc update.
        // Critical when ROTATE_REFRESH_TOKENS is enabled: the old refresh
        // token is blacklisted, so a second refresh must use the new one.
        _latestAccessToken = accessToken;
        _latestRefreshToken = refreshToken;
        _authBloc.add(AuthTokenRefreshed(
            accessToken: accessToken, refreshToken: refreshToken));
        _refreshCompleter!.complete(accessToken);
        return accessToken;
      } else if (response.statusCode == 429) {
        final retryAfter = response.headers['retry-after'];
        final seconds = int.tryParse(retryAfter ?? '') ?? 3600;
        _refreshBlockedUntil = clock.now().add(Duration(seconds: seconds));
        _log.warning('Token refresh throttled for $seconds seconds');
        _refreshCompleter!.complete(null);
        return null;
      } else {
        _refreshCompleter!.complete(null);
        return null;
      }
    } catch (e) {
      // completeError delivers to concurrent callers; rethrow delivers to direct caller
      _refreshCompleter!.completeError(e);
      rethrow;
    } finally {
      _refreshCompleter = null;
    }
  }

  /// Fails auth based on platform.
  /// On web: logs out immediately (no local data to preserve).
  /// On mobile: throws AuthSuspendedException for ReplicationBloc to catch.
  Never _failAuth(String messageKey) {
    _latestAccessToken = null;
    _latestRefreshToken = null;
    final l10n = L10n.current;
    final reason = l10n.t8(messageKey);
    final action = _isWeb
        ? l10n.t8('User.loggedOut.summary') // "Please log back in."
        : l10n.t8('User.logoutAndLogin'); // "Please log out and log back in."
    final message = '$reason $action';
    if (_isWeb) {
      _authBloc.add(Revoked());
      throw MessageException({'messages': [message]});
    } else {
      throw AuthSuspendedException(message);
    }
  }

  static Map<String, String> headers({String? accessToken}) {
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
