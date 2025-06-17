import 'dart:typed_data';
import 'dart:ui' as ui;
import 'dart:js_interop';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:web/web.dart';

/// Captures and shares a screenshot of a widget using web platform
Future<void> shareWidgetScreenshot(
  GlobalKey key, {
  String? title,
  String? text,
}) async {
  try {
    final Uint8List? imageBytes = await captureWidget(key);
    if (imageBytes == null) return;

    // Web implementation using package:web
    _shareOnWeb(imageBytes, title ?? 'Screenshot', text);
  } catch (e) {
    debugPrint('Error sharing screenshot: $e');
  }
}

/// Shares image bytes on web platform by creating a download link
void _shareOnWeb(Uint8List bytes, String fileName, String? text) {
  // Create a blob from the image bytes
  final array = <JSAny>[bytes.toJS];
  final blobParts = array.toJS;
  final options = BlobPropertyBag(type: 'image/png');
  final blob = Blob(blobParts, options);

  // Create a URL for the blob
  final url = URL.createObjectURL(blob);

  // Create a temporary link element
  final anchor = document.createElement('a') as HTMLAnchorElement;
  anchor.href = url;
  anchor.download = '$fileName.png';
  anchor.style.display = 'none';

  // Add to document body and trigger click
  document.body!.appendChild(anchor);
  anchor.click();

  // Clean up
  document.body!.removeChild(anchor);
  URL.revokeObjectURL(url);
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
