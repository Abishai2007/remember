import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:app_core/app_core.dart';
import 'package:repository/repository.dart';

class MockSettings extends Mock implements Settings {
  @override
  String? get(String key) {
    if (key == Settings.RPL_SERVER) {
      return 'https://api.example.com';
    }
    return null;
  }
}

class MockAuthBloc extends Mock implements AuthBloc {}

class MockL10n extends Mock implements L10n {}

class MockHttpClient extends Mock implements http.Client {}

class FakeAuthEvent extends Fake implements AuthEvent {}

class FakeUri extends Fake implements Uri {}

void main() {
  setUpAll(() {
    registerFallbackValue(FakeAuthEvent());
    registerFallbackValue(FakeUri());
  });

  group('AuthService', () {
    late MockSettings mockSettings;
    late MockAuthBloc mockAuthBloc;
    late MockL10n mockL10n;

    setUp(() async {
      mockSettings = MockSettings();
      mockAuthBloc = MockAuthBloc();
      mockL10n = MockL10n();

      // Reset singleton and GetIt - must await since reset() is async
      AuthService.resetInstance();
      await I.reset();

      // Register mocks
      I.registerSingleton<Settings>(mockSettings);
      I.registerSingleton<AuthBloc>(mockAuthBloc);
      I.registerSingleton<L10n>(mockL10n);

      // Default mock behaviors
      when(() => mockSettings.appVersion).thenReturn(null);
      when(() => mockL10n.locale).thenReturn(const Locale('en', 'US'));
    });

    tearDown(() async {
      AuthService.resetInstance();
      await I.reset(dispose: false);
    });

    group('headers()', () {
      test('includes X-App-Version when set', () {
        when(() => mockSettings.appVersion).thenReturn('2.5.0+123');

        final headers = AuthService.headers();

        expect(headers['X-App-Version'], '2.5.0+123');
      });

      test('excludes X-App-Version when null', () {
        when(() => mockSettings.appVersion).thenReturn(null);

        final headers = AuthService.headers();

        expect(headers.containsKey('X-App-Version'), isFalse);
      });

      test('includes Authorization with Bearer token when provided', () {
        final headers = AuthService.headers(accessToken: 'test_token_123');

        expect(headers[HttpHeaders.authorizationHeader], 'Bearer test_token_123');
      });

      test('excludes Authorization when no token provided', () {
        final headers = AuthService.headers();

        expect(headers.containsKey(HttpHeaders.authorizationHeader), isFalse);
      });

      test('includes Accept-Language header from locale', () {
        when(() => mockL10n.locale).thenReturn(const Locale('ko', 'KR'));

        final headers = AuthService.headers();

        expect(headers[HttpHeaders.acceptLanguageHeader], 'ko-KR');
      });

      test('includes Content-Type as application/json', () {
        final headers = AuthService.headers();

        expect(headers[HttpHeaders.contentTypeHeader], 'application/json; charset=utf-8');
      });

    });

    group('call() - 429 rate limiting', () {
      late AuthService authService;

      setUp(() {
        // Setup for call() tests - need AccessRemote state
        when(() => mockAuthBloc.state).thenReturn(
          const AccessRemote(accessToken: 'test_token', refreshToken: 'refresh_token'),
        );
        when(() => mockL10n.t8(any())).thenReturn('Error message');
        // Ensure locale is mocked for headers() calls during retries
        when(() => mockL10n.locale).thenReturn(const Locale('en', 'US'));

        authService = AuthService();
      });

      test('retries on 429 and returns success when retry succeeds', () {
        fakeAsync((async) {
          int callCount = 0;

          Future<http.Response?> mockRequest(Map<String, String> headers) async {
            callCount++;
            if (callCount == 1) {
              return http.Response('{"error": "rate limited"}', 429);
            }
            return http.Response('{"data": "success"}', 200);
          }

          http.Response? response;
          authService.call(mockRequest).then((r) => response = r);

          // Initial call happens immediately
          async.elapse(Duration.zero);
          expect(callCount, 1);

          // First retry after 2 seconds
          async.elapse(const Duration(seconds: 2));
          expect(callCount, 2);
          expect(response?.statusCode, 200);
        });
      });

      test('retries up to max retries on persistent 429', () {
        fakeAsync((async) {
          int callCount = 0;

          Future<http.Response?> mockRequest(Map<String, String> headers) async {
            callCount++;
            return http.Response('{"error": "rate limited"}', 429);
          }

          Object? caughtError;
          authService.call(mockRequest).then((_) {}).catchError((e) {
            caughtError = e;
            return null;
          });

          // Initial call
          async.elapse(Duration.zero);
          expect(callCount, 1);

          // Retry 1 after 2s
          async.elapse(const Duration(seconds: 2));
          expect(callCount, 2);

          // Retry 2 after 4s
          async.elapse(const Duration(seconds: 4));
          expect(callCount, 3);

          // Retry 3 after 8s - after this, throws MessageException for 429 >= 300
          async.elapse(const Duration(seconds: 8));
          expect(callCount, 4);
          // After max retries, the 429 response triggers the >= 300 error handler
          expect(caughtError, isA<MessageException>());
        });
      });

      test('does not retry on non-429 status codes', () async {
        int callCount = 0;

        Future<http.Response?> mockRequest(Map<String, String> headers) async {
          callCount++;
          return http.Response('{"data": "success"}', 200);
        }

        final response = await authService.call(mockRequest);

        expect(callCount, 1);
        expect(response.statusCode, 200);
      });

      test('succeeds on third retry after multiple 429s', () {
        fakeAsync((async) {
          int callCount = 0;

          Future<http.Response?> mockRequest(Map<String, String> headers) async {
            callCount++;
            // First 3 calls return 429, 4th succeeds
            if (callCount <= 3) {
              return http.Response('{"error": "rate limited"}', 429);
            }
            return http.Response('{"data": "success"}', 200);
          }

          http.Response? response;
          authService.call(mockRequest).then((r) => response = r);

          // Initial + 3 retries = elapse total of 2+4+8 = 14 seconds
          async.elapse(const Duration(seconds: 15));

          expect(callCount, 4); // Initial + 3 retries
          expect(response?.statusCode, 200);
        });
      });

      test('uses Retry-After header when present', () {
        fakeAsync((async) {
          int callCount = 0;

          Future<http.Response?> mockRequest(Map<String, String> headers) async {
            callCount++;
            if (callCount == 1) {
              // Server says wait 5 seconds
              return http.Response(
                '{"error": "rate limited"}',
                429,
                headers: {'retry-after': '5'},
              );
            }
            return http.Response('{"data": "success"}', 200);
          }

          http.Response? response;
          authService.call(mockRequest).then((r) => response = r);

          // Initial call
          async.elapse(Duration.zero);
          expect(callCount, 1);

          // Should wait 5 seconds (from Retry-After), not 2 seconds (exponential backoff)
          async.elapse(const Duration(seconds: 4));
          expect(callCount, 1); // Still waiting

          async.elapse(const Duration(seconds: 1));
          expect(callCount, 2); // Now retried
          expect(response?.statusCode, 200);
        });
      });

      test('caps Retry-After at 60 seconds', () {
        fakeAsync((async) {
          int callCount = 0;

          Future<http.Response?> mockRequest(Map<String, String> headers) async {
            callCount++;
            if (callCount == 1) {
              // Server says wait 120 seconds (too long, should be capped)
              return http.Response(
                '{"error": "rate limited"}',
                429,
                headers: {'retry-after': '120'},
              );
            }
            return http.Response('{"data": "success"}', 200);
          }

          http.Response? response;
          authService.call(mockRequest).then((r) => response = r);

          // Initial call
          async.elapse(Duration.zero);
          expect(callCount, 1);

          // Should fall back to exponential backoff (2s) since 120s > 60s cap
          async.elapse(const Duration(seconds: 2));
          expect(callCount, 2);
          expect(response?.statusCode, 200);
        });
      });

      test('falls back to exponential backoff when Retry-After invalid', () {
        fakeAsync((async) {
          int callCount = 0;

          Future<http.Response?> mockRequest(Map<String, String> headers) async {
            callCount++;
            if (callCount == 1) {
              return http.Response(
                '{"error": "rate limited"}',
                429,
                headers: {'retry-after': 'invalid'},
              );
            }
            return http.Response('{"data": "success"}', 200);
          }

          http.Response? response;
          authService.call(mockRequest).then((r) => response = r);

          // Initial call
          async.elapse(Duration.zero);
          expect(callCount, 1);

          // Should use exponential backoff (2s) since Retry-After is invalid
          async.elapse(const Duration(seconds: 2));
          expect(callCount, 2);
          expect(response?.statusCode, 200);
        });
      });

      test('throws MessageException if auth state changes during 429 backoff', () {
        fakeAsync((async) {
          int callCount = 0;

          Future<http.Response?> mockRequest(Map<String, String> headers) async {
            callCount++;
            return http.Response('{"error": "rate limited"}', 429);
          }

          Object? caughtError;
          authService.call(mockRequest).then((_) {}).catchError((e) {
            caughtError = e;
            return null;
          });

          // Initial call
          async.elapse(Duration.zero);
          expect(callCount, 1);

          // Simulate user logout during backoff
          when(() => mockAuthBloc.state).thenReturn(const AccessLocal());

          // Retry should detect logout and throw before making request
          async.elapse(const Duration(seconds: 2));
          expect(callCount, 1); // No retry attempted
          expect(caughtError, isA<MessageException>());
        });
      });
    });

    group('token refresh coordination', () {
      late AuthService authService;
      late MockHttpClient mockHttpClient;

      setUp(() {
        mockHttpClient = MockHttpClient();

        when(() => mockAuthBloc.state).thenReturn(
          const AccessRemote(accessToken: 'expired_token', refreshToken: 'refresh_token'),
        );
        when(() => mockAuthBloc.add(any())).thenReturn(null);
        when(() => mockL10n.t8(any())).thenReturn('Error message');

        // Register http.Client in GetIt (standard codebase pattern)
        I.registerSingleton<http.Client>(mockHttpClient);

        authService = AuthService();
      });

      test('successful refresh dispatches AuthTokenRefreshed event with new tokens', () async {
        AuthEvent? capturedEvent;
        when(() => mockAuthBloc.add(any())).thenAnswer((invocation) {
          capturedEvent = invocation.positionalArguments[0] as AuthEvent;
        });

        when(() => mockHttpClient.post(
          any(),
          body: any(named: 'body'),
          headers: any(named: 'headers'),
          encoding: any(named: 'encoding'),
        )).thenAnswer((_) async {
          return http.Response(
            '{"access": "fresh_access_token", "refresh": "fresh_refresh_token"}',
            200,
          );
        });

        int callCount = 0;
        Future<http.Response?> mockRequest(Map<String, String> headers) async {
          callCount++;
          if (callCount == 1) {
            return http.Response('{"detail": "Token expired"}', 403);
          }
          return http.Response('{"data": "success"}', 200);
        }

        await authService.call(mockRequest);

        // Verify AuthTokenRefreshed event was dispatched with correct tokens
        expect(capturedEvent, isA<AuthTokenRefreshed>());
        final refreshEvent = capturedEvent as AuthTokenRefreshed;
        expect(refreshEvent.accessToken, 'fresh_access_token');
        expect(refreshEvent.refreshToken, 'fresh_refresh_token');
      });

      test('concurrent 403s result in only one refresh HTTP call', () async {
        int refreshCallCount = 0;
        final refreshCompleter = Completer<http.Response>();

        when(() => mockHttpClient.post(
          any(),
          body: any(named: 'body'),
          headers: any(named: 'headers'),
          encoding: any(named: 'encoding'),
        )).thenAnswer((_) {
          refreshCallCount++;
          return refreshCompleter.future;
        });

        int request403Count = 0;
        Future<http.Response?> mock403Request(Map<String, String> headers) async {
          request403Count++;
          // Use lowercase header key (HttpHeaders.authorizationHeader is 'authorization')
          if (headers[HttpHeaders.authorizationHeader] == 'Bearer expired_token') {
            return http.Response('{"detail": "Token expired"}', 403);
          }
          return http.Response('{"data": "success"}', 200);
        }

        // Launch 4 concurrent calls
        final futures = [
          authService.call(mock403Request),
          authService.call(mock403Request),
          authService.call(mock403Request),
          authService.call(mock403Request),
        ];

        // Give time for calls to reach refresh
        await Future.delayed(const Duration(milliseconds: 100));

        // Complete the refresh
        refreshCompleter.complete(http.Response(
          '{"access": "new_token", "refresh": "new_refresh_token"}',
          200,
        ));

        await Future.wait(futures);

        expect(refreshCallCount, 1, reason: 'Only one refresh call should be made');
        expect(request403Count, 8);
      });

      test('all concurrent callers receive the same refreshed token', () async {
        final refreshCompleter = Completer<http.Response>();
        final tokensReceived = <String>[];

        when(() => mockHttpClient.post(
          any(),
          body: any(named: 'body'),
          headers: any(named: 'headers'),
          encoding: any(named: 'encoding'),
        )).thenAnswer((_) => refreshCompleter.future);

        Future<http.Response?> mock403Request(Map<String, String> headers) async {
          final token = headers[HttpHeaders.authorizationHeader];
          if (token == 'Bearer expired_token') {
            return http.Response('{"detail": "Token expired"}', 403);
          }
          // Capture the token used after refresh
          tokensReceived.add(token ?? 'none');
          return http.Response('{"data": "success"}', 200);
        }

        // Launch concurrent calls
        final futures = [
          authService.call(mock403Request),
          authService.call(mock403Request),
          authService.call(mock403Request),
        ];

        await Future.delayed(Duration.zero);

        // Complete refresh
        refreshCompleter.complete(http.Response(
          '{"access": "shared_new_token", "refresh": "new_refresh"}',
          200,
        ));

        await Future.wait(futures);

        // All callers should have received the same new token
        expect(tokensReceived, everyElement('Bearer shared_new_token'));
        expect(tokensReceived.length, 3);
      });

      test('failed refresh (non-200) is propagated to all waiting callers', () async {
        final refreshCompleter = Completer<http.Response>();

        when(() => mockHttpClient.post(
          any(),
          body: any(named: 'body'),
          headers: any(named: 'headers'),
          encoding: any(named: 'encoding'),
        )).thenAnswer((_) => refreshCompleter.future);

        Future<http.Response?> mock403Request(Map<String, String> headers) async {
          return http.Response('{"detail": "Token expired"}', 403);
        }

        // Launch concurrent calls
        final future1 = authService.call(mock403Request);
        final future2 = authService.call(mock403Request);

        await Future.delayed(Duration.zero);

        // Refresh fails with non-200 status
        refreshCompleter.complete(http.Response('{"detail": "Invalid refresh token"}', 401));

        // Both callers should receive AuthSuspendedException (caller decides how to handle)
        await expectLater(future1, throwsA(isA<AuthSuspendedException>()));
        await expectLater(future2, throwsA(isA<AuthSuspendedException>()));
      });

      test('network error during refresh is propagated to all waiting callers', () async {
        when(() => mockHttpClient.post(
          any(),
          body: any(named: 'body'),
          headers: any(named: 'headers'),
          encoding: any(named: 'encoding'),
        )).thenThrow(const SocketException('Network unreachable'));

        Future<http.Response?> mock403Request(Map<String, String> headers) async {
          return http.Response('{"detail": "Token expired"}', 403);
        }

        // Launch concurrent calls - both should see the same network error
        final future1 = authService.call(mock403Request);
        final future2 = authService.call(mock403Request);

        // Both callers should receive the network error as MessageException
        await expectLater(future1, throwsA(isA<MessageException>()));
        await expectLater(future2, throwsA(isA<MessageException>()));
      });

      test('persistent 403 after successful refresh throws AuthSuspendedException', () async {
        when(() => mockHttpClient.post(
          any(),
          body: any(named: 'body'),
          headers: any(named: 'headers'),
          encoding: any(named: 'encoding'),
        )).thenAnswer((_) async {
          return http.Response(
            '{"access": "new_token", "refresh": "new_refresh"}',
            200,
          );
        });

        // Request returns 403 both before AND after refresh
        Future<http.Response?> persistentlyForbiddenRequest(Map<String, String> headers) async {
          return http.Response('{"detail": "Account deactivated"}', 403);
        }

        // Should throw AuthSuspendedException (caller decides how to handle - web: logout, mobile: warning)
        await expectLater(
          authService.call(persistentlyForbiddenRequest),
          throwsA(isA<AuthSuspendedException>()),
        );
      });

      test('new 403 after completed refresh triggers fresh refresh call', () async {
        int refreshCallCount = 0;

        when(() => mockHttpClient.post(
          any(),
          body: any(named: 'body'),
          headers: any(named: 'headers'),
          encoding: any(named: 'encoding'),
        )).thenAnswer((_) async {
          refreshCallCount++;
          return http.Response(
            '{"access": "token_$refreshCallCount", "refresh": "refresh_$refreshCallCount"}',
            200,
          );
        });

        // First call: returns 403, triggers refresh, retry succeeds
        int call1Count = 0;
        Future<http.Response?> firstCallRequest(Map<String, String> headers) async {
          call1Count++;
          if (call1Count == 1) {
            return http.Response('{"detail": "Token expired"}', 403);
          }
          return http.Response('{"data": "success"}', 200);
        }

        await authService.call(firstCallRequest);
        expect(refreshCallCount, 1);

        // Second call: also returns 403 on first try, should trigger NEW refresh
        int call2Count = 0;
        Future<http.Response?> secondCallRequest(Map<String, String> headers) async {
          call2Count++;
          if (call2Count == 1) {
            return http.Response('{"detail": "Token expired"}', 403);
          }
          return http.Response('{"data": "success"}', 200);
        }

        await authService.call(secondCallRequest);
        expect(refreshCallCount, 2,
            reason: 'A new 403 after previous refresh completed should trigger fresh refresh');
      });
    });

    group('call() - error handling', () {
      late AuthService authService;

      setUp(() {
        when(() => mockAuthBloc.state).thenReturn(
          const AccessRemote(accessToken: 'test_token', refreshToken: 'refresh_token'),
        );
        when(() => mockL10n.t8(any())).thenReturn('Error message');

        authService = AuthService();
      });

      test('throws MessageException on 500+ status', () async {
        Future<http.Response?> mockRequest(Map<String, String> headers) async {
          return http.Response('{"error": "server error"}', 500);
        }

        expect(
          () => authService.call(mockRequest),
          throwsA(isA<MessageException>()),
        );
      });

      test('throws MessageException when not AccessRemote', () async {
        when(() => mockAuthBloc.state).thenReturn(const AccessLocal());

        // Need fresh instance with new state
        AuthService.resetInstance();
        authService = AuthService();

        Future<http.Response?> mockRequest(Map<String, String> headers) async {
          return http.Response('{}', 200);
        }

        expect(
          () => authService.call(mockRequest),
          throwsA(isA<MessageException>()),
        );
      });

      test('throws MessageException on 300-499 status (except 403, 404, 429)', () async {
        Future<http.Response?> mockRequest(Map<String, String> headers) async {
          return http.Response('{"messages": ["Bad request"]}', 400);
        }

        expect(
          () => authService.call(mockRequest),
          throwsA(isA<MessageException>()),
        );
      });

      test('throws NotFoundException on 404 status', () async {
        Future<http.Response?> mockRequest(Map<String, String> headers) async {
          return http.Response('{"detail": "Not found"}', 404);
        }

        expect(
          () => authService.call(mockRequest),
          throwsA(isA<NotFoundException>()),
        );
      });
    });

    group('web platform path (isWebOverride = true)', () {
      late AuthService authService;
      late MockHttpClient mockHttpClient;

      setUp(() {
        AuthService.isWebOverride = true;

        mockHttpClient = MockHttpClient();

        when(() => mockAuthBloc.state).thenReturn(
          const AccessRemote(accessToken: 'expired_token', refreshToken: 'refresh_token'),
        );
        when(() => mockAuthBloc.add(any())).thenReturn(null);
        when(() => mockL10n.t8(any())).thenReturn('Error message');

        I.registerSingleton<http.Client>(mockHttpClient);

        authService = AuthService();
      });

      tearDown(() {
        AuthService.isWebOverride = null;
      });

      test('persistent 403 after refresh dispatches Revoked and throws MessageException', () async {
        final capturedEvents = <AuthEvent>[];
        when(() => mockAuthBloc.add(any())).thenAnswer((invocation) {
          capturedEvents.add(invocation.positionalArguments[0] as AuthEvent);
        });

        // Token refresh succeeds
        when(() => mockHttpClient.post(
          any(),
          body: any(named: 'body'),
          headers: any(named: 'headers'),
          encoding: any(named: 'encoding'),
        )).thenAnswer((_) async {
          return http.Response(
            '{"access": "new_token", "refresh": "new_refresh"}',
            200,
          );
        });

        // Request returns 403 both before AND after refresh
        Future<http.Response?> persistentlyForbiddenRequest(Map<String, String> headers) async {
          return http.Response('{"detail": "Account deactivated"}', 403);
        }

        // Should throw MessageException (not AuthSuspendedException) on web
        await expectLater(
          authService.call(persistentlyForbiddenRequest),
          throwsA(isA<MessageException>()),
        );

        // Verify Revoked event was dispatched (not AuthTokenRefreshed only)
        expect(capturedEvents.whereType<Revoked>().length, 1,
            reason: 'Revoked should be dispatched on web');
      });

      test('failed token refresh dispatches Revoked and throws MessageException', () async {
        final capturedEvents = <AuthEvent>[];
        when(() => mockAuthBloc.add(any())).thenAnswer((invocation) {
          capturedEvents.add(invocation.positionalArguments[0] as AuthEvent);
        });

        // Token refresh fails with non-200
        when(() => mockHttpClient.post(
          any(),
          body: any(named: 'body'),
          headers: any(named: 'headers'),
          encoding: any(named: 'encoding'),
        )).thenAnswer((_) async {
          return http.Response('{"detail": "Invalid refresh token"}', 401);
        });

        // First request returns 403, triggering refresh
        Future<http.Response?> mock403Request(Map<String, String> headers) async {
          return http.Response('{"detail": "Token expired"}', 403);
        }

        // Should throw MessageException (not AuthSuspendedException) on web
        await expectLater(
          authService.call(mock403Request),
          throwsA(isA<MessageException>()),
        );

        // Verify Revoked event was dispatched
        expect(capturedEvents.whereType<Revoked>().length, 1,
            reason: 'Revoked should be dispatched on web when refresh fails');
      });
    });
  });
}
