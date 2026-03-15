import 'dart:async';
import 'dart:convert';

import 'package:app_core/app_core.dart';
import 'package:http/http.dart' as http;
import 'package:logging/logging.dart';
import 'package:repository/repository.dart';

import '../blocs/start/start_bloc.dart';

class StartService {
  static final _log = Logger('StartService');
  static StartService? _instance;

  factory StartService() {
    _instance ??= StartService._internal();
    return _instance!;
  }

  StartService._internal();

  /// Sends email always as lowercase
  Future<StartState> register({
    required String email,
    required String password,
    String? passwordRepeat,
  }) async {
    try {
      return await InitializationHelper.withRetry(
        () => _performRegister(email, password, passwordRepeat),
        'User registration',
        maxAttempts: 2,
        timeout: TimeoutConstants.longTimeout,
      );
    } catch (e) {
      _log.warning('User registration failed: $e');
      return SignUpFeedback(
        {'email': email, 'password': password, 'passwordRepeat': passwordRepeat ?? ''},
        messages: {'messages': [L10n.current.t8('Connection.error.title')]},
      );
    }
  }

  Future<StartState> _performRegister(String email, String password, String? passwordRepeat) async {
    final credentials =
        jsonEncode({'email': email.toLowerCase(), 'password': password});
    final client = I<http.Client>();
    try {
      final response = await client.post(
          await replicationUri('/v1/access/register/'),
          body: credentials,
          headers: AuthService.headers());
      if ([201].contains(response.statusCode)) {
        return EmailSentInfo(
          {'email': email, 'password': password, 'passwordRepeat': passwordRepeat ?? ''},
        );
      } else if (response.statusCode == 429) {
        return EmailSentInfo(
          {'email': email, 'password': password, 'passwordRepeat': passwordRepeat ?? ''},
          rateLimited: true,
        );
      } else {
        var messages = {
          'messages': [L10n.current.t8('Server.error.summary')]
        };
        if (response.statusCode < 500) {
          messages = AuthService.parseMessages(response);
        }
        return SignUpFeedback({'email': email, 'password': password, 'passwordRepeat': passwordRepeat ?? ''},
            messages: messages);
      }
    } finally {
      client.close();
    }
  }

  /// Sends email always as lowercase
  Future<StartState> login({
    required String email,
    required String password,
  }) async {
    try {
      return await InitializationHelper.withRetry(
        () => _performLogin(email, password),
        'User login',
        maxAttempts: 2,
        timeout: TimeoutConstants.longTimeout,
      );
    } catch (e) {
      _log.warning('User login failed: $e');
      return LogInFeedback(
        {'email': email, 'password': password},
        messages: {'messages': [L10n.current.t8('Connection.error.title')]},
      );
    }
  }
  
  Future<StartState> _performLogin(String email, String password) async {
    final credentials =
        jsonEncode({'email': email.toLowerCase(), 'password': password});
    final client = I<http.Client>();
    try {
      final response = await client.post(
          await replicationUri('/v1/access/token/'),
          body: credentials,
          headers: AuthService.headers());
      if ([200].contains(response.statusCode)) {
        final accessToken = jsonDecode(response.body)['access'];
        final refreshToken = jsonDecode(response.body)['refresh'];
        return LogInSuccess(Granted(email,
            AccessRemote(accessToken: accessToken, refreshToken: refreshToken)));
      } else {
        var messages = {
          'messages': [L10n.current.t8('Server.error.summary')]
        };
        if (response.statusCode < 500) {
          messages = AuthService.parseMessages(response);
        }
        return LogInFeedback({'email': email, 'password': password},
            messages: messages);
      }
    } finally {
      client.close();
    }
  }

  /// Sends email always as lowercase
  Future<StartState> forgotPassword({
    required String email,
  }) async {
    try {
      return await InitializationHelper.withRetry(
        () => _performForgotPassword(email),
        'Forgot password request',
        maxAttempts: 2,
        timeout: TimeoutConstants.longTimeout,
      );
    } catch (e) {
      _log.warning('Forgot password request failed: $e');
      return ForgotPasswordFeedback(
        {'email': email},
        messages: {'messages': [L10n.current.t8('Connection.error.title')]},
      );
    }
  }
  
  Future<StartState> _performForgotPassword(String email) async {
    final credentials = jsonEncode({'email': email.toLowerCase()});
    final client = I<http.Client>();
    try {
      final response = await client.post(
          await replicationUri('/v1/access/forgot-password/'),
          body: credentials,
          headers: AuthService.headers());
      if ([200].contains(response.statusCode)) {
        return EmailSentInfo(
          {'email': email},
        );
      } else if (response.statusCode == 429) {
        return EmailSentInfo(
          {'email': email},
          rateLimited: true,
        );
      } else {
        var messages = {
          'messages': [L10n.current.t8('Server.error.summary')]
        };
        if (response.statusCode < 500) {
          messages = AuthService.parseMessages(response);
        }
        return ForgotPasswordFeedback({'email': email}, messages: messages);
      }
    } finally {
      client.close();
    }
  }

  /// Submits the password and returns a StartState
  Future<StartState> submitPassword({
    required String password,
    required String uidb64,
    required String token,
  }) async {
    try {
      return await InitializationHelper.withRetry(
        () => _performSubmitPassword(password, uidb64, token),
        'Password reset submission',
        maxAttempts: 2,
        timeout: TimeoutConstants.longTimeout,
      );
    } catch (e) {
      _log.warning('Password reset submission failed: $e');
      return ResetPasswordFeedback(
        {'password': password},
        messages: {'messages': [L10n.current.t8('Connection.error.title')]},
        uidb64: uidb64,
        token: token,
      );
    }
  }
  
  Future<StartState> _performSubmitPassword(String password, String uidb64, String token) async {
    final body =
        jsonEncode({'password': password, 'uidb64': uidb64, 'token': token});
    final response = await http.post(
        await replicationUri('/v1/access/reset-password/'),
        body: body,
        headers: AuthService.headers());
    if ([200].contains(response.statusCode)) {
      return StartInfo(
        {'password': password},
        dialogId: 'reset-password-success',
        title: L10n.current.t8('User.resetPassword.title'),
        message: AuthService.parseMessages(response)['messages']!.join('\n'),
      );
    } else {
      var messages = {
        'messages': [L10n.current.t8('Server.error.summary')]
      };
      if (response.statusCode < 500) {
        messages = AuthService.parseMessages(response);
      }
      return ResetPasswordFeedback({'password': password},
          messages: messages, uidb64: uidb64, token: token);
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
    final response = await I<AuthService>()
        .call((headers) => http.put(uri, body: credentials, headers: headers));
    return json.decode(response.body) as Map<String, dynamic>;
  }

  /// Deletes user access
  Future<void> deleteUser({required String password}) async {
    final credentials = jsonEncode({'password': password});
    final uri = await replicationUri('/v1/access/delete-user/');
    await I<AuthService>()
        .call((headers) => http.put(uri, body: credentials, headers: headers));
  }
}
