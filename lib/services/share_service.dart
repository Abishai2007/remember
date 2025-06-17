import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'dart:html' as html;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Service for capturing and sharing screenshots of widgets
class ShareService {
  /// Captures a screenshot of a widget using a GlobalKey and shares it
  static Future<void> shareWidgetScreenshot(
    GlobalKey key, {
    String? title,
    String? text,
  }) async {
    try {
      final Uint8List? imageBytes = await _captureWidget(key);
      if (imageBytes == null) return;

      if (kIsWeb) {
        _shareOnWeb(imageBytes, title ?? 'Chart', text);
      } else {
        // Mobile platforms
        final tempDir = await getTemporaryDirectory();
        final file = File('${tempDir.path}/chart_screenshot.png');
        await file.writeAsBytes(imageBytes);

        await Share.shareXFiles(
          [XFile(file.path)],
          text: text,
          subject: title,
        );
      }
    } catch (e) {
      debugPrint('Error sharing screenshot: $e');
    }
  }

  /// Shares image bytes on web platform by creating a download link
  static void _shareOnWeb(Uint8List bytes, String fileName, String? text) {
    // Create a blob from the image bytes
    final blob = html.Blob([bytes], 'image/png');
    final url = html.Url.createObjectUrlFromBlob(blob);

    // Create a temporary link element
    final anchor = html.AnchorElement(href: url)
      ..setAttribute('download', '$fileName.png')
      ..style.display = 'none';

    // Add the link to the document body
    html.document.body?.append(anchor);

    // Create a sharing dialog if Web Share API is available
    if (html.window.navigator.share != null) {
      // Use Web Share API if available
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
    } else {
      // Fall back to download if Web Share API is not available
      anchor.click();
    }

    // Clean up
    html.document.body?.children.remove(anchor);
    html.Url.revokeObjectUrl(url);
  }

  /// Captures a widget as PNG image bytes using its GlobalKey
  static Future<Uint8List?> _captureWidget(GlobalKey key) async {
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
}


