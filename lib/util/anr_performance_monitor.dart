import 'dart:async';
import 'dart:collection';

import 'package:logging/logging.dart';

/// Performance monitoring for ANR prevention
/// Tracks operation durations and identifies potential ANR sources
class AnrPerformanceMonitor {
  static final _log = Logger('AnrPerformanceMonitor');
  static final Map<String, _OperationMetrics> _metrics = {};
  static final Queue<String> _metricsOrder = Queue<String>();
  static final Queue<_PerformanceEvent> _recentEvents = Queue();
  
  static const int _maxRecentEvents = 100;
  static const int _maxMetrics = 200; // Cap for unique operation names
  static const Duration _anrThreshold = Duration(milliseconds: 50);
  static const Duration _slowOperationThreshold = Duration(milliseconds: 100);
  static const Duration _metricsTtl = Duration(hours: 24); // TTL for metrics
  static const Duration _eventsTtl = Duration(hours: 1); // TTL for events
  
  static DateTime? _lastCleanup;
  static const Duration _cleanupInterval = Duration(minutes: 30);

  /// Monitor a potentially expensive operation
  static Future<T> monitor<T>(
    String operationName,
    Future<T> Function() operation, {
    Map<String, dynamic>? metadata,
  }) async {
    final stopwatch = Stopwatch()..start();
    final startTime = DateTime.now();
    
    try {
      final result = await operation();
      stopwatch.stop();
      
      _recordEvent(
        operationName: operationName,
        duration: stopwatch.elapsed,
        startTime: startTime,
        success: true,
        metadata: metadata,
      );
      
      return result;
    } catch (e) {
      stopwatch.stop();
      
      _recordEvent(
        operationName: operationName,
        duration: stopwatch.elapsed,
        startTime: startTime,
        success: false,
        error: e.toString(),
        metadata: metadata,
      );
      
      rethrow;
    }
  }

  /// Monitor a synchronous operation
  static T monitorSync<T>(
    String operationName,
    T Function() operation, {
    Map<String, dynamic>? metadata,
  }) {
    final stopwatch = Stopwatch()..start();
    final startTime = DateTime.now();
    
    try {
      final result = operation();
      stopwatch.stop();
      
      _recordEvent(
        operationName: operationName,
        duration: stopwatch.elapsed,
        startTime: startTime,
        success: true,
        metadata: metadata,
      );
      
      return result;
    } catch (e) {
      stopwatch.stop();
      
      _recordEvent(
        operationName: operationName,
        duration: stopwatch.elapsed,
        startTime: startTime,
        success: false,
        error: e.toString(),
        metadata: metadata,
      );
      
      rethrow;
    }
  }

  /// Record a performance event
  static void _recordEvent({
    required String operationName,
    required Duration duration,
    required DateTime startTime,
    required bool success,
    String? error,
    Map<String, dynamic>? metadata,
  }) {
    // Perform periodic cleanup to prevent unbounded memory growth
    _periodicCleanup();
    
    // Cap _metrics size and evict oldest if needed
    if (!_metrics.containsKey(operationName)) {
      if (_metrics.length >= _maxMetrics) {
        final oldestKey = _metricsOrder.removeFirst();
        _metrics.remove(oldestKey);
      }
      _metricsOrder.add(operationName);
    }
    
    // Update operation metrics
    final metrics = _metrics.putIfAbsent(
      operationName,
      () => _OperationMetrics(operationName),
    );
    metrics.recordExecution(duration, success);

    // Add to recent events
    final event = _PerformanceEvent(
      operationName: operationName,
      duration: duration,
      startTime: startTime,
      success: success,
      error: error,
      metadata: metadata,
    );
    
    _recentEvents.add(event);
    if (_recentEvents.length > _maxRecentEvents) {
      _recentEvents.removeFirst();
    }

    // Log potential ANR issues
    if (duration > _slowOperationThreshold) {
      _log.warning(
        'Slow operation detected: $operationName took ${duration.inMilliseconds}ms'
        '${error != null ? ' (error: $error)' : ''}',
      );
    }
    
    if (duration > _anrThreshold && success) {
      _log.info(
        'Operation exceeded frame budget: $operationName took ${duration.inMilliseconds}ms'
      );
    }
  }

  /// Get performance summary for debugging
  static Map<String, dynamic> getPerformanceSummary() {
    final now = DateTime.now();
    final lastHour = now.subtract(const Duration(hours: 1));
    final recentEvents = _recentEvents.where((e) => e.startTime.isAfter(lastHour)).toList();
    
    return {
      'summary': {
        'totalOperations': _metrics.length,
        'recentEventsCount': recentEvents.length,
        'anrThresholdMs': _anrThreshold.inMilliseconds,
        'slowOperationThresholdMs': _slowOperationThreshold.inMilliseconds,
      },
      'operationMetrics': _metrics.map((name, metrics) => MapEntry(name, {
        'totalExecutions': metrics.totalExecutions,
        'successRate': metrics.successRate,
        'averageDurationMs': metrics.averageDuration.inMilliseconds,
        'maxDurationMs': metrics.maxDuration.inMilliseconds,
        'anrViolations': metrics.anrViolations,
        'slowOperations': metrics.slowOperations,
      })),
      'recentSlowOperations': recentEvents
          .where((e) => e.duration > _slowOperationThreshold)
          .map((e) => {
            'operation': e.operationName,
            'durationMs': e.duration.inMilliseconds,
            'timestamp': e.startTime.toIso8601String(),
            'success': e.success,
            'error': e.error,
          })
          .toList(),
      'anrViolations': recentEvents
          .where((e) => e.duration > _anrThreshold)
          .map((e) => {
            'operation': e.operationName,
            'durationMs': e.duration.inMilliseconds,
            'timestamp': e.startTime.toIso8601String(),
          })
          .toList(),
    };
  }

  /// Get metrics for specific operation
  static Map<String, dynamic>? getOperationMetrics(String operationName) {
    final metrics = _metrics[operationName];
    if (metrics == null) return null;

    return {
      'operationName': operationName,
      'totalExecutions': metrics.totalExecutions,
      'successfulExecutions': metrics.successfulExecutions,
      'failedExecutions': metrics.failedExecutions,
      'successRate': metrics.successRate,
      'averageDurationMs': metrics.averageDuration.inMilliseconds,
      'maxDurationMs': metrics.maxDuration.inMilliseconds,
      'minDurationMs': metrics.minDuration.inMilliseconds,
      'anrViolations': metrics.anrViolations,
      'slowOperations': metrics.slowOperations,
    };
  }

  /// Perform periodic cleanup based on TTL to prevent memory leaks
  static void _periodicCleanup() {
    final now = DateTime.now();
    if (_lastCleanup != null && now.difference(_lastCleanup!) < _cleanupInterval) {
      return; // Skip cleanup if not enough time has passed
    }
    
    _lastCleanup = now;
    _cleanupExpiredData(now);
  }
  
  /// Clean up expired events and stale metrics
  static void _cleanupExpiredData(DateTime now) {
    // Clean up expired events
    final eventCutoff = now.subtract(_eventsTtl);
    while (_recentEvents.isNotEmpty && _recentEvents.first.startTime.isBefore(eventCutoff)) {
      _recentEvents.removeFirst();
    }
    
    // Clean up stale metrics (those with no recent activity)
    final metricsCutoff = now.subtract(_metricsTtl);
    final staleKeys = <String>[];
    
    for (final entry in _metrics.entries) {
      if (entry.value.lastActivity.isBefore(metricsCutoff)) {
        staleKeys.add(entry.key);
      }
    }
    
    for (final key in staleKeys) {
      _metrics.remove(key);
      _metricsOrder.remove(key);
    }
    
    if (staleKeys.isNotEmpty) {
      _log.fine('Cleaned up ${staleKeys.length} stale performance metrics');
    }
  }

  /// Clear all metrics (for testing)
  static void clearMetrics() {
    _metrics.clear();
    _metricsOrder.clear();
    _recentEvents.clear();
    _lastCleanup = null;
  }
}

/// Metrics for a specific operation
class _OperationMetrics {
  final String operationName;
  int totalExecutions = 0;
  int successfulExecutions = 0;
  int failedExecutions = 0;
  Duration totalDuration = Duration.zero;
  Duration maxDuration = Duration.zero;
  Duration minDuration = Duration.zero;
  int anrViolations = 0;
  int slowOperations = 0;
  DateTime lastActivity = DateTime.now();

  _OperationMetrics(this.operationName);

  void recordExecution(Duration duration, bool success) {
    totalExecutions++;
    totalDuration += duration;
    lastActivity = DateTime.now(); // Update activity timestamp for TTL cleanup
    
    if (success) {
      successfulExecutions++;
    } else {
      failedExecutions++;
    }

    if (duration > maxDuration) {
      maxDuration = duration;
    }
    
    if (minDuration == Duration.zero || duration < minDuration) {
      minDuration = duration;
    }

    if (duration > AnrPerformanceMonitor._anrThreshold) {
      anrViolations++;
    }
    
    if (duration > AnrPerformanceMonitor._slowOperationThreshold) {
      slowOperations++;
    }
  }

  double get successRate => totalExecutions > 0 ? successfulExecutions / totalExecutions : 0.0;
  Duration get averageDuration => totalExecutions > 0 
      ? Duration(microseconds: totalDuration.inMicroseconds ~/ totalExecutions)
      : Duration.zero;
}

/// Individual performance event
class _PerformanceEvent {
  final String operationName;
  final Duration duration;
  final DateTime startTime;
  final bool success;
  final String? error;
  final Map<String, dynamic>? metadata;

  const _PerformanceEvent({
    required this.operationName,
    required this.duration,
    required this.startTime,
    required this.success,
    this.error,
    this.metadata,
  });
}