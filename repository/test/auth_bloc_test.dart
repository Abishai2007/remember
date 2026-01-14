import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:app_core/app_core.dart';
import 'package:repository/repository.dart';

// Mock classes
class MockSettings extends Mock implements Settings {}

void main() {
  group('AuthBloc Logout Tests', () {
    late AuthBloc authBloc;
    late MockSettings mockSettings;

    setUp(() {
      // Setup mocks
      mockSettings = MockSettings();

      // Setup default mock behaviors
      when(() => mockSettings.get(any())).thenReturn(null);
      when(() => mockSettings.delete(any())).thenAnswer((_) async {});
      when(() => mockSettings.deviceId).thenReturn(123456);

      // Register dependencies
      I.registerSingleton<Settings>(mockSettings);

      authBloc = AuthBloc();
    });

    tearDown(() {
      authBloc.close();
      I.reset();
    });

    group('Revoked event', () {
      blocTest<AuthBloc, AuthState>(
        'should clear all auth settings and transition to NoAuth',
        build: () => authBloc,
        seed: () => const AccessRemote(
          accessToken: 'test_access_token',
          refreshToken: 'test_refresh_token',
        ),
        act: (bloc) => bloc.add(const Revoked()),
        expect: () => [
          const NoAuth(),
        ],
        verify: (bloc) {
          // Verify all auth-related settings are deleted
          verify(() => mockSettings.delete(Settings.ACCESS_TOKEN)).called(1);
          verify(() => mockSettings.delete(Settings.REFRESH_TOKEN)).called(1);
          verify(() => mockSettings.delete(Settings.USER_EMAIL)).called(1);
        },
      );

      blocTest<AuthBloc, AuthState>(
        'should work from AccessLocal state',
        build: () => authBloc,
        seed: () => const AccessLocal(),
        act: (bloc) => bloc.add(const Revoked()),
        expect: () => [
          const NoAuth(),
        ],
        verify: (bloc) {
          // Verify settings are still deleted even from local access
          verify(() => mockSettings.delete(Settings.ACCESS_TOKEN)).called(1);
          verify(() => mockSettings.delete(Settings.REFRESH_TOKEN)).called(1);
          verify(() => mockSettings.delete(Settings.USER_EMAIL)).called(1);
        },
      );

      blocTest<AuthBloc, AuthState>(
        'should handle Revoked from NoAuth state gracefully',
        build: () => authBloc,
        seed: () => const NoAuth(),
        act: (bloc) => bloc.add(const Revoked()),
        expect: () => [],  // No state change expected when already NoAuth
        verify: (bloc) {
          // Should still attempt to clear settings
          verify(() => mockSettings.delete(Settings.ACCESS_TOKEN)).called(1);
          verify(() => mockSettings.delete(Settings.REFRESH_TOKEN)).called(1);
          verify(() => mockSettings.delete(Settings.USER_EMAIL)).called(1);
          // Verify final state is still NoAuth
          expect(bloc.state, const NoAuth());
        },
      );

      test('should delete correct settings keys', () async {
        // Set up AuthBloc with AccessRemote state
        authBloc = AuthBloc();
        
        // Add Revoked event
        authBloc.add(const Revoked());
        
        // Wait for processing
        await Future.delayed(const Duration(milliseconds: 100));
        
        // Verify the exact settings keys that should be deleted
        verify(() => mockSettings.delete(Settings.ACCESS_TOKEN)).called(1);
        verify(() => mockSettings.delete(Settings.REFRESH_TOKEN)).called(1);
        verify(() => mockSettings.delete(Settings.USER_EMAIL)).called(1);
      });
    });

    group('Basic AuthBloc functionality', () {
      test('should start with initial state', () {
        expect(authBloc.state, isA<AuthInitialState>());
      });

      blocTest<AuthBloc, AuthState>(
        'should transition from initial state to NoAuth on AuthLoadedFromSettings',
        build: () => authBloc,
        act: (bloc) => bloc.add(AuthLoadedFromSettings()),
        expect: () => [
          const NoAuth(),
        ],
      );
    });

    group('Auth state transitions', () {
      blocTest<AuthBloc, AuthState>(
        'should maintain NoAuth state after revocation',
        build: () => authBloc,
        act: (bloc) {
          bloc.add(const Revoked());
        },
        expect: () => [
          const NoAuth(),
        ],
        verify: (bloc) {
          expect(bloc.state, const NoAuth());
        },
      );
    });

    group('AuthService reset on logout', () {
      test('should reset AuthService lazySingleton on Revoked', () async {
        // AuthService needs AuthBloc registered to construct
        I.registerSingleton<AuthBloc>(authBloc);
        // Register AuthService as lazySingleton (matching production config)
        I.registerLazySingleton<AuthService>(() => AuthService());

        // Get first instance
        final authService1 = I<AuthService>();

        // Trigger logout
        authBloc.add(const Revoked());
        await Future.delayed(const Duration(milliseconds: 100));

        // Get instance after logout - should be different (fresh)
        final authService2 = I<AuthService>();

        expect(identical(authService1, authService2), isFalse,
            reason: 'AuthService should be a new instance after logout');
      });
    });
  });
}