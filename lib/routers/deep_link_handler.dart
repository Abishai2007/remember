import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:logging/logging.dart';
import '../util/platform_channel_guard.dart';

class DeepLinkHandler {
  static const platform = MethodChannel('me.remem.web');
  static final _log = Logger('DeepLinkHandler');

  static Future<Uri?> initiallyLaunchedFromDeepLink() async {
    if (kIsWeb) return null;
    _log.fine('Checking for deep link via MethodChannel');
    final result = await PlatformChannelGuard.execute<dynamic>(
      platform.name,
      () => platform.invokeMethod('initiallyLaunchedFromDeepLink'),
    );
    _log.fine('MethodChannel result: $result');
    final uri = _handleReceivedData(result);
    _log.fine('Parsed URI: $uri');
    return uri;
  }

  static Uri? _handleReceivedData(dynamic value) {
    if (value != null) {
      if (value is String) {
        try {
          return Uri.parse(value);
        } on FormatException {
          _log.warning('Received Data($value) is not parsable into an Uri');
        }
      }
      return Uri();
    } else {
      return null;
    }
  }
}
