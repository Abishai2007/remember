import 'dart:async';
import 'dart:convert';
import 'dart:ui';

import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:logging/logging.dart';
import 'package:remem_me/services/home_widget_service.dart';
import 'package:repository/repository.dart';
import 'package:workmanager/workmanager.dart';

import 'config/config.dart';
import 'models/verse.dart';


/// Used for Background Updates using Workmanager Plugin
/// Critical: This function runs in a separate isolate and must be top-level
/// IMPORTANT: This function must be minimal and resilient to isolate issues
@pragma('vm:entry-point')
void callbackDispatcher() {
  try {
    print('WorkManager: callbackDispatcher invoked');
    
    // WorkManager background execution is enabled
    
    // Basic workmanager execution with minimal dependencies
    Workmanager().executeTask((taskName, inputData) async {
      print('WorkManager: Task execution started: $taskName');
      
      try {
        // Basic safety check
        if (taskName.isEmpty || inputData == null) {
          print('WorkManager: Invalid task parameters');
          return false;
        }
        
        // Attempt the update with configurable timeout
        final timeoutDuration = Duration(seconds: 30); // Default timeout for background tasks
        final result = await HomeWidgetTask.update(taskName, inputData).timeout(
          timeoutDuration,
          onTimeout: () {
            print('WorkManager: Task timeout after 30 seconds');
            return false;
          },
        );
        
        print('WorkManager: Task completed with result: $result');
        return result;
        
      } catch (e, stackTrace) {
        print('WorkManager: Task execution failed: $e');
        print('WorkManager: Stack trace: $stackTrace');
        
        // Return false to indicate failure, but don't crash the isolate
        return false;
      }
    });
    
    print('WorkManager: executeTask registration completed');
    
  } catch (e, stackTrace) {
    print('WorkManager: Critical error in callbackDispatcher: $e');
    print('WorkManager: Stack trace: $stackTrace');
    
    // If we can't even register the task, there's a fundamental issue
    // But don't crash - just log and return
  }
}

final _log = Logger('HomeWidgetTask');


abstract class HomeWidgetTask {
  static final _log = Logger('HomeWidgetTask');

  /// Cancel all existing WorkManager tasks
  static void cancelAllTasks() {
    try {
      print('HomeWidgetTask: Cancelling all WorkManager tasks');
      Workmanager().cancelAll();
      _log.info('All WorkManager tasks cancelled successfully');
    } catch (e) {
      _log.severe('Failed to cancel WorkManager tasks: $e');
      print('HomeWidgetTask: Cancel failed: $e');
    }
  }

  static void schedule(String? storagePath) {
    try {
      print('HomeWidgetTask: Starting schedule with storagePath: $storagePath');
      
      // WorkManager is enabled by default
      
      // Verify callback handle before proceeding
      final callback = PluginUtilities.getCallbackHandle(callbackDispatcher);
      if (callback == null) {
        _log.severe('Failed to get callback handle for callbackDispatcher - function may not be properly annotated');
        print('HomeWidgetTask: Callback handle is null - workmanager will not work');
        return;
      }
      
      print('HomeWidgetTask: Callback handle obtained: ${callback.toRawHandle()}');
      
      // Initialize workmanager with enhanced error handling
      try {
        Workmanager().initialize(
          callbackDispatcher,
          isInDebugMode: kDebugMode,
        );
        print('HomeWidgetTask: Workmanager initialized successfully');
      } catch (e) {
        _log.severe('Workmanager initialization failed: $e');
        print('HomeWidgetTask: Workmanager init error: $e');
        return;
      }
      
      // Calculate delay and create unique task name
      final initialDelay = DateService().durationUntilDayChanged();
      final DateFormat formatter = DateFormat('yyyyMMdd.HHmm');
      final taskName = 'me.remem.app.update.${formatter.format(DateTime.now())}';
      
      print('HomeWidgetTask: Scheduling task $taskName with delay: $initialDelay');
      
      // Register the task with safety checks
      try {
        Workmanager().registerOneOffTask(
          taskName,
          taskName,
          inputData: {
            'storagePath': storagePath,
          },
          initialDelay: initialDelay,
          // Remove constraints to avoid enum compatibility issues
          // The background task should run regardless of device state
        );
        
        _log.fine('HomeWidgetTask.schedule() completed - task will run in $initialDelay');
        print('HomeWidgetTask: Task registration successful');
      } catch (e) {
        _log.severe('Task registration failed: $e');
        print('HomeWidgetTask: Task registration error: $e');
      }
      
    } catch (e, stackTrace) {
      _log.severe('HomeWidgetTask.schedule() failed: $e');
      print('HomeWidgetTask: Schedule failed: $e');
      print('HomeWidgetTask: Stack trace: $stackTrace');
    }
  }

  static Future<bool> update(
      String taskName, Map<String, dynamic>? inputData) async {
    try {
      print('HomeWidgetTask: update() called with task: $taskName');
      
      // WorkManager is enabled and ready for background execution
      
      _log.fine('HomeWidgetTask.update()');
      _log.fine('taskName: $taskName');
      _log.fine('inputData: ${jsonEncode(inputData)}');
      final storagePath = inputData?['storagePath'] as String?;
      if (storagePath == null) {
        _log.severe('HomeWidgetTask.update() failed: storagePath is null');
        return false;
      }
      
      // Add timeout to prevent ANR
      return await Future.any([
        _performUpdate(storagePath),
        Future.delayed(const Duration(seconds: 25), () {
          _log.severe('HomeWidgetTask.update() timeout after 25 seconds');
          return false;
        }),
      ]);
    } catch (e) {
      _log.severe('HomeWidgetTask.update() failed: $e');
      return false;
    }
  }
  
  static Future<bool> _performUpdate(String storagePath) async {
    try {
      print('HomeWidgetTask: Starting background initialization');
      
      // Initialize logging first (safe in background isolate)
      setupLog();
      
      // Initialize Hive with extra safety checks
      print('HomeWidgetTask: Initializing Hive at path: $storagePath');
      var hive = HiveService();
      
      try {
        hive.init(storagePath);
        print('HomeWidgetTask: Hive initialized successfully');
      } catch (e) {
        print('HomeWidgetTask: Hive init failed: $e');
        return false;
      }
      
      // Register adapters with error handling
      try {
        hive.registerAdditionalAdapter<Verse>(VerseAdapter(), 'Verse'); // #10
        print('HomeWidgetTask: Verse adapter registered');
      } catch (e) {
        print('HomeWidgetTask: Adapter registration failed: $e');
        // Continue anyway, might not be critical
      }
      
      // Initialize Settings with timeout protection
      try {
        final settings = await Settings().init().timeout(
          const Duration(seconds: 10),
          onTimeout: () {
            print('HomeWidgetTask: Settings init timeout');
            throw TimeoutException('Settings initialization timeout', const Duration(seconds: 10));
          },
        );
        
        // Only register if not already registered (background isolate safety)
        if (!I.isRegistered<Settings>()) {
          I.registerSingleton<Settings>(settings);
        }
        print('HomeWidgetTask: Settings initialized');
      } catch (e) {
        print('HomeWidgetTask: Settings init failed: $e');
        return false;
      }
      
      // Schedule next update with error handling
      try {
        schedule(storagePath);
        print('HomeWidgetTask: Next update scheduled');
      } catch (e) {
        print('HomeWidgetTask: Failed to schedule next update: $e');
        // Not critical, continue with update
      }
      
      // Update widget with timeout protection
      try {
        print('HomeWidgetTask: Starting widget update');
        final updateResult = await HomeWidgetService()
            .updateFromStorage()
            .timeout(const Duration(seconds: 15), onTimeout: () {
          print('HomeWidgetTask: Widget update timeout after 15 seconds');
          return false;
        });
        
        print('HomeWidgetTask: Widget update completed: $updateResult');
        return updateResult;
      } catch (e) {
        print('HomeWidgetTask: Widget update failed: $e');
        return false;
      }
      
    } catch (e, stackTrace) {
      print('HomeWidgetTask: Critical failure in _performUpdate: $e');
      print('HomeWidgetTask: Stack trace: $stackTrace');
      return false;
    }
  }
}
