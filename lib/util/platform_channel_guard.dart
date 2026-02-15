import 'dart:async';

import 'package:logging/logging.dart';

/// Generic circuit breaker pattern for platform channel operations
/// Prevents ANR by tracking failures and temporarily blocking calls to failing channels
class PlatformChannelGuard {
  static final _log = Logger('PlatformChannelGuard');
  static final Map<String, _ChannelState> _channelStates = {};
  
  static const Duration _defaultTimeout = Duration(seconds: 10);
  static const Duration _circuitBreakerReset = Duration(minutes: 2);
  static const int _failureThreshold = 3;

  /// Execute a platform channel operation with circuit breaker protection
  static Future<T?> execute<T>(
    String channelName,
    Future<T> Function() operation, {
    Duration? timeout,
    T? fallbackValue,
  }) async {
    final state = _getOrCreateChannelState(channelName);
    final effectiveTimeout = timeout ?? _defaultTimeout;
    
    // Circuit breaker check
    if (!state.isHealthy && !_shouldResetCircuitBreaker(state)) {
      _log.warning('Circuit breaker open for channel: $channelName');
      return fallbackValue;
    }

    try {
      final result = await operation().timeout(effectiveTimeout);

      // Reset failure count and last failure on any success
      state.failureCount = 0;
      state.lastFailure = null;

      // If circuit was open, it means cooldown elapsed and this retry succeeded — restore health
      if (!state.isHealthy) {
        state.isHealthy = true;
        _log.info('Circuit breaker reset for channel: $channelName');
      }
      
      return result;
    } catch (e, stackTrace) {
      _handleChannelFailure(channelName, state, e, stackTrace);
      return fallbackValue;
    }
  }

  /// Get or create channel state for tracking
  static _ChannelState _getOrCreateChannelState(String channelName) {
    return _channelStates.putIfAbsent(
      channelName,
      () => _ChannelState(channelName: channelName),
    );
  }

  /// Handle channel failure and update circuit breaker state
  static void _handleChannelFailure(String channelName, _ChannelState state, dynamic error, StackTrace stackTrace) {
    state.failureCount++;
    state.lastFailure = DateTime.now();

    if (state.failureCount >= _failureThreshold) {
      state.isHealthy = false;
      _log.warning('Circuit breaker opened for channel: $channelName after ${state.failureCount} failures. Error: $error\n$stackTrace');
    } else {
      _log.warning('Platform channel failure ($channelName): ${state.failureCount}/$_failureThreshold - $error\n$stackTrace');
    }
  }

  /// Check if circuit breaker should reset
  static bool _shouldResetCircuitBreaker(_ChannelState state) {
    if (state.lastFailure == null) return true;
    return DateTime.now().difference(state.lastFailure!) > _circuitBreakerReset;
  }

  /// Get health status for debugging
  static Map<String, dynamic> getHealthStatus() {
    return {
      'channels': _channelStates.map((name, state) => MapEntry(name, {
        'healthy': state.isHealthy,
        'failures': state.failureCount,
        'lastFailure': state.lastFailure?.toIso8601String(),
      })),
      'thresholds': {
        'failureThreshold': _failureThreshold,
        'resetDuration': _circuitBreakerReset.inMinutes,
        'defaultTimeout': _defaultTimeout.inSeconds,
      },
    };
  }

  /// Clear all circuit breaker states (for testing)
  static void clearStates() {
    _channelStates.clear();
  }
}

/// Internal state tracking for each platform channel
class _ChannelState {
  final String channelName;
  bool isHealthy = true;
  int failureCount = 0;

  /// Timestamp of most recent failure; null means no unrecovered failures.
  DateTime? lastFailure;

  _ChannelState({required this.channelName});
}