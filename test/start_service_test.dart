import 'dart:convert';
import 'dart:ui';

import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/services/start_service.dart';
import 'package:repository/repository.dart';

class MockHttpClient extends Mock implements http.Client {}

class MockL10n extends Mock implements L10n {}

class MockSettings extends Mock implements Settings {
  @override
  String? get(String key) {
    if (key == Settings.RPL_SERVER) {
      return 'https://api.example.com';
    }
    return null;
  }
}

void main() {
  late MockHttpClient mockHttpClient;
  late MockSettings mockSettings;
  late MockL10n mockL10n;
  late StartService service;

  setUpAll(() {
    registerFallbackValue(Uri.parse('https://example.com'));
  });

  setUp(() {
    mockHttpClient = MockHttpClient();
    mockSettings = MockSettings();
    mockL10n = MockL10n();

    I.reset(dispose: false);
    I.registerSingleton<Settings>(mockSettings);
    I.registerSingleton<L10n>(mockL10n);
    I.registerSingleton<http.Client>(mockHttpClient);

    when(() => mockSettings.appVersion).thenReturn(null);
    when(() => mockL10n.locale).thenReturn(const Locale('en', 'US'));
    when(() => mockL10n.t8(any())).thenAnswer((inv) => inv.positionalArguments[0] as String);
    when(() => mockHttpClient.close()).thenReturn(null);

    service = StartService();
  });

  tearDown(() {
    I.reset(dispose: false);
  });

  group('register', () {
    test('success (201) returns EmailSentInfo', () async {
      when(() => mockHttpClient.post(any(),
              body: any(named: 'body'), headers: any(named: 'headers')))
          .thenAnswer((_) async => http.Response('{}', 201));

      final result = await service.register(
          email: 'Test@Example.com', password: 'pass123');

      expect(result, isA<EmailSentInfo>());
    });

    test('sends email as lowercase', () async {
      String? capturedBody;
      when(() => mockHttpClient.post(any(),
              body: any(named: 'body'), headers: any(named: 'headers')))
          .thenAnswer((inv) async {
        capturedBody = inv.namedArguments[#body] as String;
        return http.Response('{}', 201);
      });

      await service.register(email: 'Test@Example.COM', password: 'pass');

      expect(capturedBody, isNotNull);
      final decoded = jsonDecode(capturedBody!);
      expect(decoded['email'], 'test@example.com');
    });

    test('server error (500) returns SignUpFeedback with generic message',
        () async {
      when(() => mockHttpClient.post(any(),
              body: any(named: 'body'), headers: any(named: 'headers')))
          .thenAnswer((_) async => http.Response('{}', 500));

      final result = await service.register(
          email: 'test@example.com', password: 'pass');

      expect(result, isA<SignUpFeedback>());
      final feedback = result as SignUpFeedback;
      expect(feedback.messages['messages'], isNotEmpty);
    });

    test('rate limited (429) returns EmailSentInfo with rateLimited flag',
        () async {
      final errorBody = jsonEncode({
        'messages': ['Too many activation emails sent']
      });
      when(() => mockHttpClient.post(any(),
              body: any(named: 'body'), headers: any(named: 'headers')))
          .thenAnswer((_) async => http.Response(errorBody, 429));

      final result = await service.register(
          email: 'test@example.com', password: 'pass');

      expect(result, isA<EmailSentInfo>());
      final info = result as EmailSentInfo;
      expect(info.rateLimited, isTrue);
      expect(info.credentials['email'], 'test@example.com');
    });

    test('validation error (400) returns SignUpFeedback with parsed messages',
        () async {
      final errorBody = jsonEncode({
        'email': ['This email is already taken.']
      });
      when(() => mockHttpClient.post(any(),
              body: any(named: 'body'), headers: any(named: 'headers')))
          .thenAnswer((_) async => http.Response(errorBody, 400));

      final result = await service.register(
          email: 'test@example.com', password: 'pass');

      expect(result, isA<SignUpFeedback>());
      final feedback = result as SignUpFeedback;
      expect(feedback.messages['email'], contains('This email is already taken.'));
    });
  });

  group('login', () {
    test('success (200) returns LogInSuccess with tokens', () async {
      final responseBody = jsonEncode({
        'access': 'access-token-123',
        'refresh': 'refresh-token-456',
      });
      when(() => mockHttpClient.post(any(),
              body: any(named: 'body'), headers: any(named: 'headers')))
          .thenAnswer((_) async => http.Response(responseBody, 200));

      final result =
          await service.login(email: 'test@example.com', password: 'pass');

      expect(result, isA<LogInSuccess>());
      final success = result as LogInSuccess;
      expect(success.granted.access.accessToken, 'access-token-123');
      expect(success.granted.access.refreshToken, 'refresh-token-456');
    });

    test('sends email as lowercase', () async {
      String? capturedBody;
      final responseBody = jsonEncode({
        'access': 'token',
        'refresh': 'token',
      });
      when(() => mockHttpClient.post(any(),
              body: any(named: 'body'), headers: any(named: 'headers')))
          .thenAnswer((inv) async {
        capturedBody = inv.namedArguments[#body] as String;
        return http.Response(responseBody, 200);
      });

      await service.login(email: 'USER@EXAMPLE.COM', password: 'pass');

      final decoded = jsonDecode(capturedBody!);
      expect(decoded['email'], 'user@example.com');
    });

    test('invalid credentials (401) returns LogInFeedback', () async {
      final errorBody = jsonEncode({
        'detail': 'No active account found with the given credentials'
      });
      when(() => mockHttpClient.post(any(),
              body: any(named: 'body'), headers: any(named: 'headers')))
          .thenAnswer((_) async => http.Response(errorBody, 401));

      final result =
          await service.login(email: 'test@example.com', password: 'wrong');

      expect(result, isA<LogInFeedback>());
      final feedback = result as LogInFeedback;
      expect(feedback.messages['messages'],
          contains('No active account found with the given credentials'));
    });

    test('server error (500) returns LogInFeedback with generic message',
        () async {
      when(() => mockHttpClient.post(any(),
              body: any(named: 'body'), headers: any(named: 'headers')))
          .thenAnswer((_) async => http.Response('{}', 500));

      final result =
          await service.login(email: 'test@example.com', password: 'pass');

      expect(result, isA<LogInFeedback>());
    });
  });

  group('forgotPassword', () {
    test('success (200) returns EmailSentInfo', () async {
      when(() => mockHttpClient.post(any(),
              body: any(named: 'body'), headers: any(named: 'headers')))
          .thenAnswer((_) async => http.Response('{}', 200));

      final result =
          await service.forgotPassword(email: 'test@example.com');

      expect(result, isA<EmailSentInfo>());
    });

    test('sends email as lowercase', () async {
      String? capturedBody;
      when(() => mockHttpClient.post(any(),
              body: any(named: 'body'), headers: any(named: 'headers')))
          .thenAnswer((inv) async {
        capturedBody = inv.namedArguments[#body] as String;
        return http.Response('{}', 200);
      });

      await service.forgotPassword(email: 'USER@EXAMPLE.COM');

      final decoded = jsonDecode(capturedBody!);
      expect(decoded['email'], 'user@example.com');
    });

    test('rate limited (429) returns EmailSentInfo with rateLimited flag',
        () async {
      final errorBody = jsonEncode({
        'messages': ['Too many password reset requests']
      });
      when(() => mockHttpClient.post(any(),
              body: any(named: 'body'), headers: any(named: 'headers')))
          .thenAnswer((_) async => http.Response(errorBody, 429));

      final result =
          await service.forgotPassword(email: 'test@example.com');

      expect(result, isA<EmailSentInfo>());
      final info = result as EmailSentInfo;
      expect(info.rateLimited, isTrue);
    });

    test('error response returns ForgotPasswordFeedback', () async {
      final errorBody = jsonEncode({
        'email': ['No account with this email.']
      });
      when(() => mockHttpClient.post(any(),
              body: any(named: 'body'), headers: any(named: 'headers')))
          .thenAnswer((_) async => http.Response(errorBody, 400));

      final result =
          await service.forgotPassword(email: 'nobody@example.com');

      expect(result, isA<ForgotPasswordFeedback>());
      final feedback = result as ForgotPasswordFeedback;
      expect(feedback.messages['email'],
          contains('No account with this email.'));
    });
  });
}
