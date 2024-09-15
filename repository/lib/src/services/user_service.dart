import 'dart:async';
import 'dart:convert';

import 'package:app_core/app_core.dart';
import 'package:http/http.dart' as http;
import 'package:repository/src/blocs/user/user_bloc.dart';

import '../../repository.dart';

class UserService {
  static UserService? _instance;
  late AuthService _auth;

  factory UserService() {
    _instance ??= UserService._internal();
    return _instance!;
  }

  UserService._internal() {
    _auth = di<AuthService>();
  }

  /// Sends email always as lowercase
  Future<UserState> register({
    required String email,
    required String password,
  }) async {
    final credentials =
        jsonEncode({'email': email.toLowerCase(), 'password': password});
    final client = di<http.Client>();
    try {
      final response = await client.post(
          await replicationUri('/v1/access/register/'),
          body: credentials,
          headers: AuthService.headers());
      if ([201].contains(response.statusCode)) {
        return UserInfo(
            L10n.current.t8('User.register.title'),
            AuthService.parseMessages(json
                    .decode(utf8.decode(response.body.codeUnits)))['messages']!
                .join('/n'),
            {'email': email, 'password': password});
      } else {
        var messages = {
          'messages': [L10n.current.t8('Server.error.summary')]
        };
        if (response.statusCode < 500) {
          messages =
              AuthService.parseMessages(response);
        }
        return SignUpFeedback(
            messages, {'email': email, 'password': password});
      }
    } on Exception {
      var messages = {
        'messages': [L10n.current.t8('Connection.error.title')]
      };
      return SignUpFeedback(messages, {'email': email, 'password': password});
    } finally {
      client.close();
    }
  }

  /// Sends email always as lowercase
  Future<UserState> login({
    required String email,
    required String password,
  }) async {
    final credentials =
        jsonEncode({'email': email.toLowerCase(), 'password': password});
    final client = di<http.Client>();
    try {
      final response = await client.post(
          await replicationUri('/v1/access/token/'),
          body: credentials,
          headers: AuthService.headers());
      if ([200].contains(response.statusCode)) {
        final accessToken = jsonDecode(response.body)['access'];
        final refreshToken = jsonDecode(response.body)['refresh'];
        return LoginSuccess(Granted(
            email, Access(accessToken: accessToken, refreshToken: refreshToken)));
      } else {
        var messages = {
          'messages': [L10n.current.t8('Server.error.summary')]
        };
        if (response.statusCode < 500) {
          messages = AuthService.parseMessages(response);
        }
        return LogInFeedback(messages, {'email': email, 'password': password});
      }
    } on Exception catch (e) {
      var messages = {
        'messages': [
          '${L10n.current.t8('Connection.error.title')} (${e.runtimeType}: $e)'
        ]
      };
      return LogInFeedback(messages, {'email': email, 'password': password});
    } finally {
      client.close();
    }
  }

  /// Sends email always as lowercase
  Future<UserState> forgotPassword({
    required String email,
  }) async {
    final credentials = jsonEncode({'email': email.toLowerCase()});
    final client = di<http.Client>();
    try {
      final response = await client.post(
          await replicationUri('/v1/access/forgot-password/'),
          body: credentials,
          headers: AuthService.headers());
      if ([200].contains(response.statusCode)) {
        return UserInfo(L10n.current.t8('User.resetPassword.title'),
          AuthService.parseMessages(response)['messages']!.join('/n'), {
          'email': email
        });
      } else {
        var messages = {
          'messages': [L10n.current.t8('Server.error.summary')]
        };
        if (response.statusCode < 500) {
          messages = AuthService.parseMessages(response);
        }
        return ForgotPasswordFeedback(messages, {'email': email});
      }
    } on Exception {
      var messages = {
        'messages': [L10n.current.t8('Connection.error.title')]
      };
      return ForgotPasswordFeedback(messages, {'email': email});
    } finally {
      client.close();
    }
  }

  /// Sends email always as lowercase
  Future<Map<String, dynamic>> changeEmail({
    required String email,
    required String password,
  }) async {
    final credentials =
        jsonEncode({'email': email.toLowerCase(), 'password': password});
    final uri = await replicationUri('/v1/access/change-email/');
    final response = await _auth.call(
        (headers) => http.put(uri, body: credentials, headers: headers));
    return json.decode(response.body) as Map<String, dynamic>;
  }

  /// Deletes user access
  Future<void> deleteUser({required String password}) async {
    final credentials = jsonEncode({'password': password});
    final uri = await replicationUri('/v1/access/delete-user/');
    await _auth.call((headers) => http.put(uri, body: credentials, headers: headers));
  }
}
