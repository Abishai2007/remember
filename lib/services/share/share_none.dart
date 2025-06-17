// filepath: /Users/pes/IdeaProjects/rm_app/lib/services/share/share_none.dart
import 'dart:typed_data';
import 'package:flutter/material.dart';

/// Stub implementation for sharing screenshots
/// Used as a fallback for tests or unsupported platforms
Future<void> shareWidgetScreenshot(
  GlobalKey key, {
  String? title,
  String? text,
}) async {
  // No-op implementation for testing environments
  debugPrint('Sharing not supported in this environment');
}

/// Captures a widget as PNG image bytes using its GlobalKey
Future<Uint8List?> captureWidget(GlobalKey key) async {
  try {
    return null; // Stub implementation returns null
  } catch (e) {
    debugPrint('Error capturing widget: $e');
    return null;
  }
}
