import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:logging/logging.dart';

/// Service to manage daily widget update scheduling using AlarmManager on Android
class WidgetSchedulerService {
  static final _log = Logger('WidgetSchedulerService');
  static const _schedulerChannel = MethodChannel('me.remem.widget_scheduler');

  static WidgetSchedulerService? _instance;
  
  factory WidgetSchedulerService() {
    return _instance ??= WidgetSchedulerService._internal();
  }
  
  WidgetSchedulerService._internal();

  /// Schedule daily widget updates at 2:01 AM
  Future<bool> scheduleDailyUpdates() async {
    try {
      if (kIsWeb) {
        _log.info('Widget scheduling not needed on web platform');
        return true;
      }

      if (!Platform.isAndroid) {
        _log.info('Widget scheduling only supported on Android');
        return true;
      }

      _log.info('Scheduling daily widget updates');
      final result = await _schedulerChannel.invokeMethod('scheduleDailyWidgetUpdate');
      _log.info('Daily widget updates scheduled: $result');
      return result == true;
    } catch (e, stackTrace) {
      _log.severe('Failed to schedule daily widget updates: $e', e, stackTrace);
      return false;
    }
  }

  /// Cancel scheduled daily widget updates
  Future<bool> cancelDailyUpdates() async {
    try {
      if (kIsWeb) {
        _log.info('Widget scheduling not applicable on web platform');
        return true;
      }

      if (!Platform.isAndroid) {
        _log.info('Widget scheduling only supported on Android');
        return true;
      }

      _log.info('Cancelling daily widget updates');
      final result = await _schedulerChannel.invokeMethod('cancelDailyWidgetUpdate');
      _log.info('Daily widget updates cancelled: $result');
      return result == true;
    } catch (e, stackTrace) {
      _log.severe('Failed to cancel daily widget updates: $e', e, stackTrace);
      return false;
    }
  }
}