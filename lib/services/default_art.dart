import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:logging/logging.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:app_core/app_core.dart';


class DefaultArt {
  static final _log = Logger('DefaultArt');
  static final DefaultArt _instance = DefaultArt._internal();
  late Future<void> init;
  Uri? _uri;

  factory DefaultArt() {
    return _instance;
  }

  DefaultArt._internal() {
    init = _init();
  }

  Future<void> _init() async {
    try {
      _uri = await InitializationHelper.withRetry(
        _createUri,
        'DefaultArt initialization',
        timeout: TimeoutConstants.assetLoadTimeout,
      );
    } catch (e) {
      _log.fine('DefaultArt initialization failed, using fallback: $e');
      _uri = Uri.parse('assets/icon/app.png'); // Fallback on failure
    }
  }

  Uri get uri {
    return _uri ?? Uri.parse('assets/icon/app.png'); // Fallback URI
  }

  Future<Uri> _createUri() async {
    if (kIsWeb) return Uri.parse('assets/icon/app.png');
    
    Directory appDir = await getApplicationDocumentsDirectory();
    ByteData bytes = await rootBundle.load('assets/icon/app.png');
    File file = File(join(appDir.path, 'app.png'));
    File newFile = await file.writeAsBytes(bytes.buffer.asUint8List());
    
    return Uri.file(newFile.path);
  }

}
