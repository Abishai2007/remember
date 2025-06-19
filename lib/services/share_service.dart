import 'package:flutter/material.dart';

// Import the platform-specific implementations
import 'share/share.dart' as share;

/// Service for capturing and sharing screenshots of widgets
class ShareService {
  /// Captures a screenshot of a widget using a GlobalKey and shares it
  static Future<void> shareWidgetScreenshot(
    GlobalKey key, {
    String? title,
    String? text,
  }) async {
    // Delegate to the platform-specific implementation
    await share.shareWidgetScreenshot(key, title: title, text: text);
  }
}
