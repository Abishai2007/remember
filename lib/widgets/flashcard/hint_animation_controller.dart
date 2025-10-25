import 'package:flutter/material.dart';

/// Manages a single hint animation with state tracking.
///
/// This helper class encapsulates the common pattern of:
/// - Creating an AnimationController with a fixed duration
/// - Tracking whether the hint was previously shown
/// - Automatically forwarding/reversing based on visibility changes
/// - Preventing re-animation of already-visible hints
///
/// Used by [_AnimatedHintsContent] to manage subtitle, tags, and beginning hints.
class HintAnimationController {
  /// The underlying animation controller
  final AnimationController controller;

  /// Tracks whether this hint was shown in the previous state
  bool _wasShown = false;

  /// Creates a hint animation controller with 400ms duration
  HintAnimationController(TickerProvider vsync)
      : controller = AnimationController(
          duration: const Duration(milliseconds: 400),
          vsync: vsync,
        );

  /// Updates visibility state and triggers animation if changed.
  ///
  /// If [shouldShow] differs from the previous state:
  /// - true: forward animation (fade in)
  /// - false: reverse animation (fade out)
  ///
  /// If [shouldShow] matches previous state, no animation occurs.
  void updateVisibility(bool shouldShow) {
    if (shouldShow != _wasShown) {
      if (shouldShow) {
        controller.forward();
      } else {
        controller.reverse();
      }
      _wasShown = shouldShow;
    }
  }

  /// Initializes the controller to match the initial visibility state.
  ///
  /// This prevents unwanted animation on first render by setting
  /// the controller value directly to the target state:
  /// - true: value = 1.0 (fully visible, no fade-in)
  /// - false: value = 0.0 (fully hidden)
  void initialize(bool initialState) {
    controller.value = initialState ? 1.0 : 0.0;
    _wasShown = initialState;
  }

  /// Disposes the underlying animation controller.
  /// Must be called in the parent widget's dispose method.
  void dispose() {
    controller.dispose();
  }
}
