// filepath: /Users/pes/IdeaProjects/rm_app/lib/services/share/share_io.dart
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Captures and shares a screenshot of a widget using mobile platforms (iOS/Android)
Future<void> shareWidgetScreenshot(
  GlobalKey key, {
  String? title,
  String? text,
}) async {
  try {
    final Uint8List? imageBytes = await captureWidget(key);
    if (imageBytes == null) return;

    // Mobile platforms
    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/screenshot.png');
    await file.writeAsBytes(imageBytes);

    await Share.shareXFiles(
      [XFile(file.path)],
      text: text,
      subject: title,
    );
  } catch (e) {
    debugPrint('Error sharing screenshot: $e');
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
