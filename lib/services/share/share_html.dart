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
    await _shareOnWeb(imageBytes, title ?? 'Screenshot', text ?? '');
  } catch (e) {
    debugPrint('Error sharing screenshot: $e');
  }
}

/// Shares image bytes on web platform using Web Share API when available
/// Falls back to download when Web Share API is not supported
Future<void> _shareOnWeb(Uint8List bytes, String fileName, String text) async {
  // Create a blob from the image bytes
  final array = <JSAny>[bytes.toJS];
  final blobParts = array.toJS;
  final options = BlobPropertyBag(type: 'image/png');
  final blob = Blob(blobParts, options);

  // Try to use the Web Share API if supported
  if (_isWebShareSupported()) {
    try {
      // Create a file from the blob
      final imageFile = File(
        blobParts,
        '$fileName.png',
        FilePropertyBag(type: 'image/png'),
      );

      // Create share data with title, text and the file
      final shareData = ShareData(
        title: fileName,
        text: text,
      );

      // Check if file sharing is supported before trying to use it
      if (_canShareWithFiles()) {
        try {
          // Add files to the share data - create a file list
          final fileList = <File>[imageFile];
          shareData.files = fileList.toJS;

          // Try sharing with files
          final sharePromise = window.navigator.share(shareData);
          await sharePromise.toDart;
          return;
        } catch (e) {
          debugPrint('Web Share API with files failed: $e - trying without files');
          // If sharing with files fails, try without files
          shareData.files = <File>[].toJS;
          final sharePromise = window.navigator.share(shareData);
          await sharePromise.toDart;
          return;
        }
      } else {
        // If file sharing is not supported, just share the text
        final sharePromise = window.navigator.share(shareData);
        await sharePromise.toDart;
        return;
      }
    } catch (e) {
      debugPrint('Web Share API failed: $e - falling back to download');
    }
  }

  // Fallback: Create a download if Web Share API is not supported
  final url = URL.createObjectURL(blob);

  final anchor = document.createElement('a') as HTMLAnchorElement;
  anchor.href = url;
  anchor.download = '$fileName.png';
  anchor.style.display = 'none';

  document.body!.appendChild(anchor);
  anchor.click();

  document.body!.removeChild(anchor);
  URL.revokeObjectURL(url);
}

/// Check if browser supports Web Share API
bool _isWebShareSupported() {
  try {
    // Using 'dynamic' to avoid the tear-off restriction
    // ignore: avoid_dynamic_calls
    final dynamic navDynamic = window.navigator;
    return navDynamic.share != null;
  } catch (e) {
    return false;
  }
}

/// Check if browser supports Web Share API with files
bool _canShareWithFiles() {
  try {
    // Create a test ShareData with files
    final testFile = File(
      <JSAny>[].toJS,
      'test.png',
      FilePropertyBag(type: 'image/png'),
    );

    // Create a file list
    final fileList = <File>[testFile];
    final testData = ShareData(files: fileList.toJS);

    // Use dynamic to avoid tear-off issues
    // ignore: avoid_dynamic_calls
    final dynamic navDynamic = window.navigator;
    return navDynamic.canShare != null && navDynamic.canShare(testData);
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
