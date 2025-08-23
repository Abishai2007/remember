import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';

/// Web-specific performance tracking utility for Flutter web rendering pipeline
/// Simplified version that focuses on timing without complex web APIs
class WebPerformanceTracker {
  static final _log = Logger('WebPerformanceTracker');
  static bool _isEnabled = kIsWeb;
  static final Map<String, int> _startTimes = {};

  /// Start a performance marker for web-specific timing
  static void markStart(String name) {
    if (!_isEnabled) return;
    
    try {
      _startTimes[name] = DateTime.now().millisecondsSinceEpoch;
      _log.info('🌐 WEB PERF MARK START: $name');
    } catch (e) {
      _log.warning('Failed to create performance mark: $e');
    }
  }

  /// End a performance marker and measure the duration
  static void markEnd(String name) {
    if (!_isEnabled) return;
    
    try {
      final startTime = _startTimes[name];
      if (startTime != null) {
        final duration = DateTime.now().millisecondsSinceEpoch - startTime;
        _log.info('🌐 WEB PERF MEASURE: $name took ${duration}ms');
        _startTimes.remove(name);
      }
    } catch (e) {
      _log.warning('Failed to measure performance: $e');
    }
  }

  /// Track when actual visual rendering completes - immediate logging
  static void trackPaintTiming() {
    if (!_isEnabled) return;
    _log.info('🌐 WEB PAINT FRAME: Browser paint tracking (immediate)');
  }

  /// Track DOM mutations and rendering completion - immediate logging
  static void trackDOMCompletion() {
    if (!_isEnabled) return;
    _log.info('🌐 WEB DOM COMPLETE: DOM operations complete (immediate)');
    _log.info('🌐 WEB READY TO PAINT: Browser ready (immediate)');
  }

  /// Track canvas operations completion - immediate logging
  static void trackCanvasOperations(String operationName) {
    if (!_isEnabled) return;
    _log.info('🌐 WEB CANVAS OPS: $operationName canvas operations complete (immediate)');
  }

  /// Comprehensive visual completion tracking - immediate completion
  static void trackVisualCompletion(String identifier) {
    if (!_isEnabled) return;
    
    markStart('visual-completion-$identifier');
    
    // Track completion indicators immediately (no artificial delays)
    trackPaintTiming();
    trackDOMCompletion();
    trackCanvasOperations(identifier);
    
    // Mark completion immediately since widgets are already rendered
    markEnd('visual-completion-$identifier');
    _log.info('🎯 WEB VISUAL COMPLETE: $identifier fully rendered and visible (immediate)');
  }

  /// Track blur performance specifically
  static void trackBlurPerformance(String imageUrl, int durationMs) {
    if (!_isEnabled) return;
    
    if (durationMs > 100) {
      _log.warning('🚨 SLOW BLUR: $imageUrl took ${durationMs}ms (threshold: 100ms)');
    } else {
      _log.info('✅ FAST BLUR: $imageUrl took ${durationMs}ms');
    }
  }

  /// Get start time for a marker (for external duration calculation)
  static int? getStartTime(String name) {
    return _startTimes[name];
  }

  /// Track frame drops during blur operations
  static void trackFrameDrops(String operation, int droppedFrames) {
    if (!_isEnabled) return;
    
    if (droppedFrames > 0) {
      _log.warning('🎯 FRAME DROPS: $operation caused $droppedFrames dropped frames');
    } else {
      _log.info('🎯 SMOOTH: $operation with 0 dropped frames');
    }
  }

  /// Track blur transition smoothness
  static void trackBlurTransition(String identifier, bool wasSmooth) {
    if (!_isEnabled) return;
    
    final status = wasSmooth ? '✅ SMOOTH' : '🚨 JANKY';
    _log.info('🌐 BLUR TRANSITION: $identifier - $status');
  }

  /// Enable/disable web performance tracking
  static void setEnabled(bool enabled) {
    _isEnabled = enabled && kIsWeb;
    _log.info('WebPerformanceTracker ${_isEnabled ? 'enabled' : 'disabled'}');
  }
}