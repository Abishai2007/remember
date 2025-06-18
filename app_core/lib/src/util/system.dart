import 'dart:io';

import 'package:flutter/foundation.dart';

class SystemUtil {
  static bool isAppleSystem() {
    return kIsWeb
        ? [TargetPlatform.iOS, TargetPlatform.macOS]
            .contains(defaultTargetPlatform)
        : Platform.isIOS || Platform.isMacOS;
  }
}
