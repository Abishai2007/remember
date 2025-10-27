import 'package:flutter/services.dart';
import 'package:logging/logging.dart';

class DeepLinkHandler {
  static const platform = MethodChannel('me.remem.web');
  static final _log = Logger('DeepLinkHandler');

  static Future<Uri?> initiallyLaunchedFromDeepLink() async {
    _log.fine('Checking for deep link via MethodChannel');
    try {
      final result = await platform.invokeMethod('initiallyLaunchedFromDeepLink');
      _log.fine('MethodChannel result: $result');
      final uri = _handleReceivedData(result);
      _log.fine('Parsed URI: $uri');
      return uri;
    } catch (e, stackTrace) {
      _log.warning('Error invoking MethodChannel: $e\n$stackTrace');
      rethrow;
    }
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
