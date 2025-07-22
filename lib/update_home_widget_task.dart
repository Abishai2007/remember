import 'dart:convert';
import 'dart:ui';

import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_ce_flutter/adapters.dart';
import 'package:intl/intl.dart';
import 'package:logging/logging.dart';
import 'package:remem_me/services/home_widget_service.dart';
import 'package:repository/repository.dart';
import 'package:workmanager/workmanager.dart';

import 'config/config.dart';
import 'models/verse.dart';


/// Used for Background Updates using Workmanager Plugin
@pragma('vm:entry-point')
void callbackDispatcher() {
  try {
    Workmanager().executeTask((taskName, inputData) async {
      return await HomeWidgetTask.update(taskName, inputData);
    });
  } catch (e) {
    _log.severe('Background task failed: $e');
  }
}

final _log = Logger('HomeWidgetTask');


abstract class HomeWidgetTask {
  static final _log = Logger('HomeWidgetTask');

  static void schedule(String? storagePath) {
    try {
      // Get callback handle to ensure proper registration
      final callback = PluginUtilities.getCallbackHandle(callbackDispatcher);
      if (callback == null) {
        _log.severe('Failed to get callback handle for callbackDispatcher');
        return;
      }
      
      Workmanager().initialize(
        callbackDispatcher,
        isInDebugMode: kDebugMode,
      );
      final initialDelay = DateService().durationUntilDayChanged();
      final DateFormat formatter = DateFormat('yyyyMMdd.HHmm');
      final taskName = 'me.remem.app.update.${formatter.format(DateTime.now())}';
      Workmanager().registerOneOffTask(
        taskName,
        taskName,
        inputData: {
          'storagePath': storagePath,
        },
        initialDelay: initialDelay,
      );
      _log.fine('HomeWidgetTask.schedule() in $initialDelay');
    } catch (e) {
      _log.severe('HomeWidgetTask.schedule() failed: $e');
    }
  }

  static Future<bool> update(
      String taskName, Map<String, dynamic>? inputData) async {
    try {
      _log.fine('HomeWidgetTask.update()');
      _log.fine('taskName: $taskName');
      _log.fine('inputData: ${jsonEncode(inputData)}');
      final storagePath = inputData?['storagePath'] as String?;
      if (storagePath == null) {
        _log.severe('HomeWidgetTask.update() failed: storagePath is null');
        return false;
      }
      setupLog();
      HiveService().init(storagePath);
      Hive.registerAdapter<Verse>(VerseAdapter()); // #10
      I.registerSingleton<Settings>(await Settings().init());
      schedule(storagePath);
      return HomeWidgetService().updateFromStorage();
    } catch (e) {
      _log.severe('HomeWidgetTask.update() failed: $e');
      return false;
    }
  }
}
