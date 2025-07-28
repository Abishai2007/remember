import 'dart:async';
import 'package:logging/logging.dart';
import 'timeout_constants.dart';

/// Simple utilities for service initialization
class InitializationHelper {
  static final _log = Logger('InitializationHelper');

  /// Executes an operation with simple retry logic
  static Future<T> withRetry<T>(
    Future<T> Function() operation,
    String operationName, {
    int maxAttempts = TimeoutConstants.maxRetryAttempts,
    Duration timeout = TimeoutConstants.standardTimeout,
  }) async {
    for (int attempt = 0; attempt < maxAttempts; attempt++) {
      try {
        return await operation().timeout(timeout);
      } catch (e) {
        if (attempt == maxAttempts - 1) rethrow;
        _log.fine('$operationName attempt ${attempt + 1} failed, retrying: $e');
        await Future.delayed(TimeoutConstants.initialRetryDelay);
      }
    }
    throw StateError('Unreachable');
  }

  /// Creates an initialization guard to prevent concurrent initialization
  static Future<void> Function(Future<void> Function() operation) createInitGuard() {
    Future<void>? _initFuture;
    return (Future<void> Function() operation) async {
      _initFuture ??= operation();
      return _initFuture!;
    };
  }
}