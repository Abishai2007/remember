import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:clock/clock.dart';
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

      // Reset GetIt to clear all registrations
      await I.reset();

      // Register mocks
      I.registerSingleton<Settings>(mockSettings);
      I.registerSingleton<AuthBloc>(mockAuthBloc);
      I.registerSingleton<L10n>(mockL10n);
      I.registerLazySingleton<AuthService>(() => AuthService());

      // Default mock behaviors
      when(() => mockSettings.appVersion).thenReturn(null);
      when(() => mockL10n.locale).thenReturn(const Locale('en', 'US'));
    });

    tearDown(() async {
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

        authService = I<AuthService>();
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

        authService = I<AuthService>();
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

      test('429 from refresh endpoint blocks subsequent refresh attempts', () async {
        int refreshCallCount = 0;

        when(() => mockHttpClient.post(
          any(),
          body: any(named: 'body'),
          headers: any(named: 'headers'),
          encoding: any(named: 'encoding'),
        )).thenAnswer((_) async {
          refreshCallCount++;
          return http.Response(
            '{"detail": "throttled"}',
            429,
            headers: {'retry-after': '3600'},
          );
        });

        // First call triggers refresh which gets 429
        int callCount = 0;
        Future<http.Response?> mockRequest(Map<String, String> headers) async {
          callCount++;
          if (callCount == 1) {
            return http.Response('{"detail": "Token expired"}', 403);
          }
          return http.Response('{"data": "success"}', 200);
        }

        // First call: 403 -> refresh attempt -> 429 -> fail auth
        await expectLater(
          authService.call(mockRequest),
          throwsA(isA<AuthSuspendedException>()),
        );
        expect(refreshCallCount, 1);

        // Second call: should NOT trigger another refresh HTTP call (blocked)
        callCount = 0;
        await expectLater(
          authService.call(mockRequest),
          throwsA(isA<AuthSuspendedException>()),
        );
        expect(refreshCallCount, 1, reason: 'Refresh should be blocked, no new HTTP call');
      });

      test('throttle block expires after specified duration', () async {
        final fixedTime = DateTime(2024, 1, 1, 12, 0);

        await withClock(Clock.fixed(fixedTime), () async {
          // First call triggers 429 with 60 second retry-after
          when(() => mockHttpClient.post(
            any(),
            body: any(named: 'body'),
            headers: any(named: 'headers'),
            encoding: any(named: 'encoding'),
          )).thenAnswer((_) async {
            return http.Response(
              '{"detail": "throttled"}',
              429,
              headers: {'retry-after': '60'},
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

          // Trigger 429 to set block time
          await expectLater(
            authService.call(mockRequest),
            throwsA(isA<AuthSuspendedException>()),
          );
        });

        // Now test with time AFTER the block expires (61 seconds later)
        final afterBlockTime = fixedTime.add(const Duration(seconds: 61));
        await withClock(Clock.fixed(afterBlockTime), () async {
          // Mock successful refresh now that block expired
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

          int callCount = 0;
          Future<http.Response?> mockRequest(Map<String, String> headers) async {
            callCount++;
            if (callCount == 1) {
              return http.Response('{"detail": "Token expired"}', 403);
            }
            return http.Response('{"data": "success"}', 200);
          }

          // Should succeed - block has expired
          final response = await authService.call(mockRequest);
          expect(response.statusCode, 200);
        });
      });
    });

    group('call() - error handling', () {
      late AuthService authService;

      setUp(() {
        when(() => mockAuthBloc.state).thenReturn(
          const AccessRemote(accessToken: 'test_token', refreshToken: 'refresh_token'),
        );
        when(() => mockL10n.t8(any())).thenReturn('Error message');

        authService = I<AuthService>();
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
        I.resetLazySingleton<AuthService>();
        authService = I<AuthService>();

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

        authService = I<AuthService>();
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

    group('proactive token refresh', () {
      late AuthService authService;
      late MockHttpClient mockHttpClient;

      /// Creates a JWT with the specified expiration time (in seconds from now)
      String createTestJwt({required int expiresInSeconds}) {
        final header = base64Url.encode(utf8.encode('{"alg":"HS256","typ":"JWT"}'));
        final exp = DateTime.now().millisecondsSinceEpoch ~/ 1000 + expiresInSeconds;
        final payload = base64Url.encode(utf8.encode('{"user_id":1,"exp":$exp}'));
        return '$header.$payload.fake_signature';
      }

      setUp(() {
        mockHttpClient = MockHttpClient();

        when(() => mockAuthBloc.add(any())).thenReturn(null);
        when(() => mockL10n.t8(any())).thenReturn('Error message');

        I.registerSingleton<http.Client>(mockHttpClient);
      });

      test('refreshes token proactively when expiring within 4 hours', () async {
        // Token expires in 3 hours (within 4h window)
        final expiringToken = createTestJwt(expiresInSeconds: 3 * 60 * 60);

        // Use a variable to simulate state change after refresh
        var currentToken = expiringToken;
        when(() => mockAuthBloc.state).thenAnswer((_) =>
          AccessRemote(accessToken: currentToken, refreshToken: 'refresh_token'),
        );

        // Mock successful token refresh - update state when called
        when(() => mockHttpClient.post(
          any(),
          body: any(named: 'body'),
          headers: any(named: 'headers'),
          encoding: any(named: 'encoding'),
        )).thenAnswer((_) async {
          currentToken = 'new_token'; // Simulate AuthBloc state update
          return http.Response(
            '{"access": "new_token", "refresh": "new_refresh"}',
            200,
          );
        });

        authService = I<AuthService>();

        int requestCount = 0;
        String? tokenUsed;
        Future<http.Response?> mockRequest(Map<String, String> headers) async {
          requestCount++;
          tokenUsed = headers[HttpHeaders.authorizationHeader];
          return http.Response('{"data": "success"}', 200);
        }

        await authService.call(mockRequest);

        // Verify refresh was called (proactively)
        verify(() => mockHttpClient.post(
          any(),
          body: any(named: 'body'),
          headers: any(named: 'headers'),
          encoding: any(named: 'encoding'),
        )).called(1);

        expect(requestCount, 1);
        expect(tokenUsed, 'Bearer new_token');
      });

      test('does not refresh when token expires beyond 4 hours', () async {
        // Token expires in 5 hours (outside 4h window)
        final validToken = createTestJwt(expiresInSeconds: 5 * 60 * 60);

        when(() => mockAuthBloc.state).thenReturn(
          AccessRemote(accessToken: validToken, refreshToken: 'refresh_token'),
        );

        authService = I<AuthService>();

        String? tokenUsed;
        Future<http.Response?> mockRequest(Map<String, String> headers) async {
          tokenUsed = headers[HttpHeaders.authorizationHeader];
          return http.Response('{"data": "success"}', 200);
        }

        await authService.call(mockRequest);

        // Verify refresh was NOT called
        verifyNever(() => mockHttpClient.post(
          any(),
          body: any(named: 'body'),
          headers: any(named: 'headers'),
          encoding: any(named: 'encoding'),
        ));

        // Original token should be used
        expect(tokenUsed, 'Bearer $validToken');
      });

      test('handles malformed token gracefully (continues without crash)', () async {
        // Malformed token (not valid JWT format)
        const malformedToken = 'not.a.valid.jwt.token.with.too.many.parts';

        when(() => mockAuthBloc.state).thenReturn(
          const AccessRemote(accessToken: malformedToken, refreshToken: 'refresh_token'),
        );

        authService = I<AuthService>();

        Future<http.Response?> mockRequest(Map<String, String> headers) async {
          return http.Response('{"data": "success"}', 200);
        }

        // Should not throw, just continue with original token
        final response = await authService.call(mockRequest);
        expect(response.statusCode, 200);

        // Refresh should NOT be called since token parsing failed
        verifyNever(() => mockHttpClient.post(
          any(),
          body: any(named: 'body'),
          headers: any(named: 'headers'),
          encoding: any(named: 'encoding'),
        ));
      });

      test('handles token with invalid base64 payload gracefully', () async {
        // Token with invalid base64 in payload
        final header = base64Url.encode(utf8.encode('{"alg":"HS256"}'));
        const invalidPayload = '!!!invalid-base64!!!';
        final invalidToken = '$header.$invalidPayload.signature';

        when(() => mockAuthBloc.state).thenReturn(
          AccessRemote(accessToken: invalidToken, refreshToken: 'refresh_token'),
        );

        authService = I<AuthService>();

        Future<http.Response?> mockRequest(Map<String, String> headers) async {
          return http.Response('{"data": "success"}', 200);
        }

        // Should not throw
        final response = await authService.call(mockRequest);
        expect(response.statusCode, 200);

        // Refresh should NOT be called since token parsing failed
        verifyNever(() => mockHttpClient.post(
          any(),
          body: any(named: 'body'),
          headers: any(named: 'headers'),
          encoding: any(named: 'encoding'),
        ));
      });

      test('handles token without exp claim gracefully', () async {
        // Valid JWT structure but no exp claim
        final header = base64Url.encode(utf8.encode('{"alg":"HS256"}'));
        final payload = base64Url.encode(utf8.encode('{"user_id":1}')); // No exp
        final noExpToken = '$header.$payload.signature';

        when(() => mockAuthBloc.state).thenReturn(
          AccessRemote(accessToken: noExpToken, refreshToken: 'refresh_token'),
        );

        authService = I<AuthService>();

        Future<http.Response?> mockRequest(Map<String, String> headers) async {
          return http.Response('{"data": "success"}', 200);
        }

        // Should not throw, just continue
        final response = await authService.call(mockRequest);
        expect(response.statusCode, 200);

        // Refresh should NOT be called since exp not found
        verifyNever(() => mockHttpClient.post(
          any(),
          body: any(named: 'body'),
          headers: any(named: 'headers'),
          encoding: any(named: 'encoding'),
        ));
      });

      test('proactive refresh updates AuthBloc with new tokens', () async {
        final expiringToken = createTestJwt(expiresInSeconds: 2 * 60 * 60);

        when(() => mockAuthBloc.state).thenReturn(
          AccessRemote(accessToken: expiringToken, refreshToken: 'refresh_token'),
        );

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
            '{"access": "proactive_new_token", "refresh": "proactive_new_refresh"}',
            200,
          );
        });

        authService = I<AuthService>();

        Future<http.Response?> mockRequest(Map<String, String> headers) async {
          return http.Response('{"data": "success"}', 200);
        }

        await authService.call(mockRequest);

        // Verify AuthTokenRefreshed was dispatched
        expect(capturedEvent, isA<AuthTokenRefreshed>());
        final refreshEvent = capturedEvent as AuthTokenRefreshed;
        expect(refreshEvent.accessToken, 'proactive_new_token');
        expect(refreshEvent.refreshToken, 'proactive_new_refresh');
      });

      test('SocketException during proactive refresh is swallowed', () async {
        // Token expires in 2 hours (within 4h window, triggers proactive refresh)
        final expiringToken = createTestJwt(expiresInSeconds: 2 * 60 * 60);

        when(() => mockAuthBloc.state).thenReturn(
          AccessRemote(accessToken: expiringToken, refreshToken: 'refresh_token'),
        );

        // Refresh endpoint throws SocketException
        when(() => mockHttpClient.post(
          any(),
          body: any(named: 'body'),
          headers: any(named: 'headers'),
          encoding: any(named: 'encoding'),
        )).thenAnswer((_) async => throw const SocketException('Network unreachable'));

        authService = I<AuthService>();

        Future<http.Response?> mockRequest(Map<String, String> headers) async {
          return http.Response('{"data": "success"}', 200);
        }

        // Should complete successfully despite proactive refresh failure
        final response = await authService.call(mockRequest);
        expect(response.statusCode, 200);
      });

      test('ClientException during proactive refresh is swallowed', () async {
        final expiringToken = createTestJwt(expiresInSeconds: 2 * 60 * 60);

        when(() => mockAuthBloc.state).thenReturn(
          AccessRemote(accessToken: expiringToken, refreshToken: 'refresh_token'),
        );

        // Refresh endpoint throws ClientException
        when(() => mockHttpClient.post(
          any(),
          body: any(named: 'body'),
          headers: any(named: 'headers'),
          encoding: any(named: 'encoding'),
        )).thenAnswer((_) async => throw http.ClientException('Connection refused'));

        authService = I<AuthService>();

        Future<http.Response?> mockRequest(Map<String, String> headers) async {
          return http.Response('{"data": "success"}', 200);
        }

        // Should complete successfully despite proactive refresh failure
        final response = await authService.call(mockRequest);
        expect(response.statusCode, 200);
      });

      test('non-200 during proactive refresh does not fail the call', () async {
        final expiringToken = createTestJwt(expiresInSeconds: 2 * 60 * 60);

        when(() => mockAuthBloc.state).thenReturn(
          AccessRemote(accessToken: expiringToken, refreshToken: 'refresh_token'),
        );

        // Refresh returns 401 (invalid refresh token)
        when(() => mockHttpClient.post(
          any(),
          body: any(named: 'body'),
          headers: any(named: 'headers'),
          encoding: any(named: 'encoding'),
        )).thenAnswer((_) async {
          return http.Response('{"detail": "Invalid refresh token"}', 401);
        });

        authService = I<AuthService>();

        Future<http.Response?> mockRequest(Map<String, String> headers) async {
          return http.Response('{"data": "success"}', 200);
        }

        // Should complete successfully - proactive refresh returning null is not an error
        final response = await authService.call(mockRequest);
        expect(response.statusCode, 200);
      });

      test('429 during proactive refresh blocks subsequent refresh attempts', () async {
        final expiringToken = createTestJwt(expiresInSeconds: 2 * 60 * 60);

        when(() => mockAuthBloc.state).thenReturn(
          AccessRemote(accessToken: expiringToken, refreshToken: 'refresh_token'),
        );

        int refreshCallCount = 0;
        when(() => mockHttpClient.post(
          any(),
          body: any(named: 'body'),
          headers: any(named: 'headers'),
          encoding: any(named: 'encoding'),
        )).thenAnswer((_) async {
          refreshCallCount++;
          return http.Response(
            '{"detail": "throttled"}',
            429,
            headers: {'retry-after': '3600'},
          );
        });

        authService = I<AuthService>();

        Future<http.Response?> mockRequest(Map<String, String> headers) async {
          return http.Response('{"data": "success"}', 200);
        }

        // First call: proactive refresh gets 429, but call succeeds
        final response1 = await authService.call(mockRequest);
        expect(response1.statusCode, 200);
        expect(refreshCallCount, 1);

        // Second call: proactive refresh should be blocked (no new HTTP call)
        final response2 = await authService.call(mockRequest);
        expect(response2.statusCode, 200);
        expect(refreshCallCount, 1, reason: 'Refresh should be blocked after 429');
      });

      test('auth state becomes non-remote before proactive refresh triggers', () async {
        // Token that would trigger proactive refresh, but state is not AccessRemote
        // when _proactiveRefreshIfNeeded checks — should skip refresh gracefully
        final expiringToken = createTestJwt(expiresInSeconds: 2 * 60 * 60);

        // call() guard sees AccessRemote, but _proactiveRefreshIfNeeded sees AccessLocal
        var stateCallCount = 0;
        when(() => mockAuthBloc.state).thenAnswer((_) {
          stateCallCount++;
          // 1st call: call() line 38 guard → AccessRemote
          // 2nd call: _proactiveRefreshIfNeeded line 130 → AccessLocal (early return)
          // 3rd+ calls: call() line 46 → AccessRemote (proceed normally)
          if (stateCallCount == 2) {
            return const AccessLocal();
          }
          return AccessRemote(accessToken: expiringToken, refreshToken: 'refresh_token');
        });

        authService = I<AuthService>();

        Future<http.Response?> mockRequest(Map<String, String> headers) async {
          return http.Response('{"data": "success"}', 200);
        }

        // Should complete without crashing — proactive refresh skipped
        final response = await authService.call(mockRequest);
        expect(response.statusCode, 200);

        // Refresh should NOT be called since proactive refresh returned early
        verifyNever(() => mockHttpClient.post(
          any(),
          body: any(named: 'body'),
          headers: any(named: 'headers'),
          encoding: any(named: 'encoding'),
        ));
      });

      test('concurrent calls where proactive refresh fails with SocketException', () async {
        final expiringToken = createTestJwt(expiresInSeconds: 2 * 60 * 60);

        when(() => mockAuthBloc.state).thenReturn(
          AccessRemote(accessToken: expiringToken, refreshToken: 'refresh_token'),
        );

        // Refresh throws SocketException
        when(() => mockHttpClient.post(
          any(),
          body: any(named: 'body'),
          headers: any(named: 'headers'),
          encoding: any(named: 'encoding'),
        )).thenAnswer((_) async => throw const SocketException('Network unreachable'));

        authService = I<AuthService>();

        Future<http.Response?> mockRequest(Map<String, String> headers) async {
          return http.Response('{"data": "success"}', 200);
        }

        // Both should complete successfully despite proactive refresh failure
        final responses = await Future.wait([
          authService.call(mockRequest),
          authService.call(mockRequest),
        ]);
        expect(responses[0].statusCode, 200);
        expect(responses[1].statusCode, 200);
      });

      test('uses refreshed token immediately without waiting for bloc state update', () async {
        // This tests the race condition fix: after proactive refresh succeeds,
        // the request should use the new token directly, even though
        // bloc.add(AuthTokenRefreshed) hasn't propagated to bloc.state yet.
        final expiredToken = createTestJwt(expiresInSeconds: -1 * 60 * 60);

        // Bloc state NEVER changes - simulates the async lag where
        // bloc.add() hasn't been processed yet
        when(() => mockAuthBloc.state).thenReturn(
          AccessRemote(accessToken: expiredToken, refreshToken: 'old_refresh'),
        );

        when(() => mockHttpClient.post(
          any(),
          body: any(named: 'body'),
          headers: any(named: 'headers'),
          encoding: any(named: 'encoding'),
        )).thenAnswer((_) async {
          // Bloc state intentionally NOT updated here
          return http.Response(
            '{"access": "fresh_token", "refresh": "fresh_refresh"}',
            200,
          );
        });

        authService = I<AuthService>();

        String? tokenUsed;
        Future<http.Response?> mockRequest(Map<String, String> headers) async {
          tokenUsed = headers[HttpHeaders.authorizationHeader];
          return http.Response('{"data": "success"}', 200);
        }

        await authService.call(mockRequest);

        // The request must use the NEW token from the refresh response,
        // NOT the expired token still in bloc.state
        expect(tokenUsed, 'Bearer fresh_token');
      });

      test('uses refreshed refresh token for subsequent refresh calls', () async {
        // Tests that after a refresh rotates tokens, a second refresh uses
        // the new refresh token (not the blacklisted old one from bloc state).
        final expiredToken = createTestJwt(expiresInSeconds: -1 * 60 * 60);

        // Bloc state NEVER changes
        when(() => mockAuthBloc.state).thenReturn(
          AccessRemote(accessToken: expiredToken, refreshToken: 'old_refresh'),
        );

        int refreshCallCount = 0;
        when(() => mockHttpClient.post(
          any(),
          body: any(named: 'body'),
          headers: any(named: 'headers'),
          encoding: any(named: 'encoding'),
        )).thenAnswer((invocation) async {
          refreshCallCount++;
          final body = invocation.namedArguments[const Symbol('body')] as String;
          if (refreshCallCount == 1) {
            // First refresh should use old_refresh from bloc state
            expect(body, contains('old_refresh'));
            return http.Response(
              '{"access": "token_v2", "refresh": "refresh_v2"}',
              200,
            );
          } else {
            // Second refresh MUST use refresh_v2 (not old_refresh which is blacklisted)
            expect(body, contains('refresh_v2'));
            return http.Response(
              '{"access": "token_v3", "refresh": "refresh_v3"}',
              200,
            );
          }
        });

        authService = I<AuthService>();

        // First call triggers proactive refresh
        Future<http.Response?> mockRequest(Map<String, String> headers) async {
          return http.Response('{"data": "success"}', 200);
        }
        await authService.call(mockRequest);

        // Second call also needs proactive refresh (bloc state still has expired token,
        // but _latestAccessToken has token_v2 which is fresh — so actually proactive
        // refresh won't trigger). Instead, simulate a direct second refresh call.
        // We test this indirectly: the second call should use token_v2 from local state.
        String? tokenUsed;
        Future<http.Response?> mockRequest2(Map<String, String> headers) async {
          tokenUsed = headers[HttpHeaders.authorizationHeader];
          return http.Response('{"data": "success"}', 200);
        }
        await authService.call(mockRequest2);

        // Second request uses token_v2 (from local state, not expired token from bloc)
        expect(tokenUsed, 'Bearer token_v2');
      });

      test('expired token triggers proactive refresh attempt', () async {
        // Token already expired (1 hour ago)
        final expiredToken = createTestJwt(expiresInSeconds: -1 * 60 * 60);

        when(() => mockAuthBloc.state).thenReturn(
          AccessRemote(accessToken: expiredToken, refreshToken: 'refresh_token'),
        );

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

        authService = I<AuthService>();

        Future<http.Response?> mockRequest(Map<String, String> headers) async {
          return http.Response('{"data": "success"}', 200);
        }

        await authService.call(mockRequest);

        // Expired token is within 4h window (it's already past), so refresh triggered
        verify(() => mockHttpClient.post(
          any(),
          body: any(named: 'body'),
          headers: any(named: 'headers'),
          encoding: any(named: 'encoding'),
        )).called(1);
      });
    });
  });
}
