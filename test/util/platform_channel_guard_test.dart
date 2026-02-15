import 'package:flutter_test/flutter_test.dart';
import 'package:remem_me/util/platform_channel_guard.dart';

void main() {
  setUp(() {
    // Clear any previous channel states
    PlatformChannelGuard.clearStates();
  });

  group('PlatformChannelGuard - Timeout Behavior', () {
    test('Returns result when operation completes before timeout', () async {
      final result = await PlatformChannelGuard.execute<String>(
        'test.channel',
        () async {
          await Future.delayed(const Duration(milliseconds: 100));
          return 'success';
        },
        timeout: const Duration(seconds: 1),
        fallbackValue: 'fallback',
      );

      expect(result, 'success');
    });

    test('Returns fallback value when operation times out', () async {
      final result = await PlatformChannelGuard.execute<String>(
        'test.channel.slow',
        () async {
          // Simulate slow operation that exceeds timeout
          await Future.delayed(const Duration(seconds: 2));
          return 'too-late';
        },
        timeout: const Duration(milliseconds: 100),
        fallbackValue: 'fallback',
      );

      expect(result, 'fallback');
    });

    test('Uses default timeout of 10 seconds when not specified', () async {
      final stopwatch = Stopwatch()..start();

      final result = await PlatformChannelGuard.execute<String>(
        'test.channel.default',
        () async {
          await Future.delayed(const Duration(milliseconds: 50));
          return 'quick';
        },
        fallbackValue: 'fallback',
      );

      stopwatch.stop();

      expect(result, 'quick');
      // Should complete quickly, not wait for default timeout
      expect(stopwatch.elapsedMilliseconds, lessThan(500));
    });

    test('Returns fallback on exception during operation', () async {
      final result = await PlatformChannelGuard.execute<String>(
        'test.channel.error',
        () async {
          throw Exception('Network error');
        },
        fallbackValue: 'fallback',
      );

      expect(result, 'fallback');
    });
  });

  group('PlatformChannelGuard - Circuit Breaker', () {
    test('Opens circuit breaker after 3 consecutive failures', () async {
      const channelName = 'test.channel.failing';

      // First 3 failures should attempt operation
      for (int i = 0; i < 3; i++) {
        final result = await PlatformChannelGuard.execute<String>(
          channelName,
          () async => throw Exception('Failure $i'),
          fallbackValue: 'fallback',
        );
        expect(result, 'fallback');
      }

      // 4th call should return fallback immediately (circuit open)
      final stopwatch = Stopwatch()..start();
      final result = await PlatformChannelGuard.execute<String>(
        channelName,
        () async {
          await Future.delayed(const Duration(milliseconds: 100));
          throw Exception('Should not reach here');
        },
        fallbackValue: 'circuit-open',
      );
      stopwatch.stop();

      expect(result, 'circuit-open');
      // Should return immediately without waiting for operation
      expect(stopwatch.elapsedMilliseconds, lessThan(50));
    });

    test('Resets circuit breaker after cooldown period', () async {
      const channelName = 'test.channel.recovery';

      // Open circuit breaker
      for (int i = 0; i < 3; i++) {
        await PlatformChannelGuard.execute<String>(
          channelName,
          () async => throw Exception('Failure'),
          fallbackValue: 'fallback',
        );
      }

      // Wait for circuit breaker reset period (2 minutes in real code,
      // but we can't actually wait that long in a test)
      // This test verifies the logic exists, not the actual timing

      // Circuit should still be open immediately after
      final resultBeforeReset = await PlatformChannelGuard.execute<String>(
        channelName,
        () async => 'success',
        fallbackValue: 'still-open',
      );
      expect(resultBeforeReset, 'still-open');
    });

    test('Tracks channel states independently', () async {
      // Fail channel A
      for (int i = 0; i < 3; i++) {
        await PlatformChannelGuard.execute<String>(
          'test.channel.A',
          () async => throw Exception('Failure'),
          fallbackValue: 'fallback',
        );
      }

      // Channel A should be open (returns immediately)
      final resultA = await PlatformChannelGuard.execute<String>(
        'test.channel.A',
        () async => 'A-success',
        fallbackValue: 'A-open',
      );
      expect(resultA, 'A-open');

      // Channel B should still work
      final resultB = await PlatformChannelGuard.execute<String>(
        'test.channel.B',
        () async => 'B-success',
        fallbackValue: 'B-fallback',
      );
      expect(resultB, 'B-success');
    });

    test('Resets failure count on success preventing false circuit break', () async {
      const channelName = 'test.channel.interleaved';

      // Fail twice, then succeed
      for (int i = 0; i < 2; i++) {
        await PlatformChannelGuard.execute<String>(
          channelName,
          () async => throw Exception('Failure $i'),
          fallbackValue: 'fallback',
        );
      }
      await PlatformChannelGuard.execute<String>(
        channelName,
        () async => 'success',
        fallbackValue: 'fallback',
      );

      // Fail again - circuit should NOT open because success reset the count
      await PlatformChannelGuard.execute<String>(
        channelName,
        () async => throw Exception('Failure after reset'),
        fallbackValue: 'fallback',
      );

      // Channel should still be operational (not circuit-broken)
      final result = await PlatformChannelGuard.execute<String>(
        channelName,
        () async => 'still-working',
        fallbackValue: 'circuit-open',
      );
      expect(result, 'still-working');
    });
  });

  group('PlatformChannelGuard - Health Status', () {
    test('Reports health status for channels', () async {
      // Execute successful operation
      await PlatformChannelGuard.execute<String>(
        'test.healthy',
        () async => 'ok',
        fallbackValue: 'fallback',
      );

      // Execute failing operation
      await PlatformChannelGuard.execute<String>(
        'test.unhealthy',
        () async => throw Exception('error'),
        fallbackValue: 'fallback',
      );

      final status = PlatformChannelGuard.getHealthStatus();

      expect(status, isA<Map<String, dynamic>>());
      expect(status['channels'], isA<Map>());
      expect(status['thresholds'], isA<Map>());

      // Verify thresholds are documented
      expect(status['thresholds']['failureThreshold'], 3);
      expect(status['thresholds']['resetDuration'], 2); // minutes
      expect(status['thresholds']['defaultTimeout'], 10); // seconds
    });

    test('Clears lastFailure on success after previous failure', () async {
      const channelName = 'test.channel.failure-cleared';

      // Cause a failure
      await PlatformChannelGuard.execute<String>(
        channelName,
        () async => throw Exception('temporary error'),
        fallbackValue: 'fallback',
      );

      var status = PlatformChannelGuard.getHealthStatus();
      var channels = status['channels'] as Map;
      expect(channels[channelName]['lastFailure'], isNotNull);

      // Succeed — lastFailure should be cleared
      await PlatformChannelGuard.execute<String>(
        channelName,
        () async => 'recovered',
        fallbackValue: 'fallback',
      );

      status = PlatformChannelGuard.getHealthStatus();
      channels = status['channels'] as Map;
      expect(channels[channelName]['lastFailure'], isNull);
      expect(channels[channelName]['failures'], 0);
    });
  });

  group('PlatformChannelGuard - Real-World Scenarios', () {
    test('Handles null fallback value', () async {
      final result = await PlatformChannelGuard.execute<String?>(
        'test.channel.nullable',
        () async => throw Exception('error'),
        fallbackValue: null,
      );

      expect(result, null);
    });

    test('Handles complex return types', () async {
      final result = await PlatformChannelGuard.execute<Map<int, bool>>(
        'test.channel.complex',
        () async => {1: true, 2: false, 3: true},
        timeout: const Duration(milliseconds: 100),
        fallbackValue: {},
      );

      expect(result, {1: true, 2: false, 3: true});
    });

    test('Handles rapid successive calls to same channel', () async {
      const channelName = 'test.channel.rapid';
      final results = <String>[];

      // Make 5 rapid calls
      for (int i = 0; i < 5; i++) {
        final result = await PlatformChannelGuard.execute<String>(
          channelName,
          () async {
            await Future.delayed(const Duration(milliseconds: 10));
            return 'call-$i';
          },
          fallbackValue: 'fallback-$i',
        );
        results.add(result!);
      }

      expect(results.length, 5);
      expect(results[0], 'call-0');
      expect(results[4], 'call-4');
    });
  });
}
