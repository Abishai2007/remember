import 'dart:typed_data';
import 'dart:ui' as ui;
import 'dart:html' as html;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Captures and shares a screenshot of a widget using web platform
/// Uses only dart:html for web API interaction
Future<void> shareWidgetScreenshot(
  GlobalKey key, {
  String? title,
  String? text,
}) async {
  try {
    final Uint8List? imageBytes = await captureWidget(key);
    if (imageBytes == null) return;

    // Web implementation using dart:html
    _shareOnWeb(imageBytes, title ?? 'Screenshot', text);
  } catch (e) {
    debugPrint('Error sharing screenshot: $e');
  }
}

/// Shares image bytes on web platform using Web Share API
/// Falls back to download when Web Share API is not supported
void _shareOnWeb(Uint8List bytes, String fileName, String? text) {
  // Create a blob from the image bytes
  final blob = html.Blob([bytes], 'image/png');
  final url = html.Url.createObjectUrlFromBlob(blob);

  // Create a temporary link element
  final anchor = html.AnchorElement(href: url)
    ..setAttribute('download', '$fileName.png')
    ..style.display = 'none';

  // Add the link to the document body
  html.document.body?.append(anchor);

  // Try to use the Web Share API if available
  if (_isWebShareSupported()) {
    try {
      // Use Web Share API
      final shareData = <String, dynamic>{
        'files': [
          html.File([blob], '$fileName.png', {'type': 'image/png'})
        ],
      };

      if (text != null) {
        shareData['text'] = text;
      }

      if (fileName.isNotEmpty) {
        shareData['title'] = fileName;
      }

      html.window.navigator.share(shareData);
    } catch (e) {
      debugPrint('Web Share API failed: $e - falling back to download');
      anchor.click();
    }
  } else {
    // Fall back to download if Web Share API is not available
    anchor.click();
  }

  // Clean up
  html.document.body?.children.remove(anchor);
  html.Url.revokeObjectUrl(url);
}

/// Check if browser supports Web Share API
bool _isWebShareSupported() {
  try {
    return html.window.navigator.share != null;
  } catch (e) {
    return false;
  }
}

/// Captures a widget as PNG image bytes using its GlobalKey
Future<Uint8List?> captureWidget(GlobalKey key) async {
  try {
    final RenderRepaintBoundary? boundary =
        key.currentContext?.findRenderObject() as RenderRepaintBoundary?;

    if (boundary == null) return null;

    // Capture the widget as an image
    final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
    final ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);

    return byteData?.buffer.asUint8List();
  } catch (e) {
    debugPrint('Error capturing widget: $e');
    return null;
  }
}
