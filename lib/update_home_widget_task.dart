import 'dart:async';
import 'dart:convert';
import 'dart:ui';

import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:logging/logging.dart';
import 'package:path_provider/path_provider.dart';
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
    debugPrint('WorkManager: callbackDispatcher invoked');
    
    // Ensure Flutter binding is initialized for background isolate
    WidgetsFlutterBinding.ensureInitialized();
    
    // WorkManager background execution is enabled
    
    // Basic workmanager execution with minimal dependencies
    Workmanager().executeTask((taskName, inputData) async {
      debugPrint('WorkManager: Task execution started: $taskName');
      
      try {
        // Basic safety check
        if (taskName == null || taskName.isEmpty || inputData == null) {
          debugPrint('WorkManager: Invalid task parameters - taskName: $taskName, inputData: $inputData');
          return false;
        }
        
        // Attempt the update with configurable timeout
        final timeoutDuration = Duration(seconds: 30); // Default timeout for background tasks
        final result = await HomeWidgetTask.update(taskName, inputData).timeout(
          timeoutDuration,
          onTimeout: () {
            debugPrint('WorkManager: Task timeout after 30 seconds');
            return false;
          },
        );
        
        debugPrint('WorkManager: Task completed with result: $result');
        return result;
        
      } catch (e, stackTrace) {
        debugPrint('WorkManager: Task execution failed: $e');
        debugPrint('WorkManager: Stack trace: $stackTrace');
        
        // Return false to indicate failure, but don't crash the isolate
        return false;
      }
    });
    
    debugPrint('WorkManager: executeTask registration completed');
    
  } catch (e, stackTrace) {
    debugPrint('WorkManager: Critical error in callbackDispatcher: $e');
    debugPrint('WorkManager: Stack trace: $stackTrace');
    
    // If we can't even register the task, there's a fundamental issue
    // But don't crash - just log and return
  }
}



abstract class HomeWidgetTask {
  static final _log = Logger('HomeWidgetTask');

  /// Cancel all existing WorkManager tasks
  static Future<void> cancelAllTasks() async {
    try {
      _log.info('Cancelling all WorkManager tasks');
      await Future.microtask(() {
        Workmanager().cancelAll();
      }).timeout(const Duration(seconds: 2), onTimeout: () {
        _log.warning('Cancel timeout, continuing anyway');
      });
      _log.info('All WorkManager tasks cancelled successfully');
    } catch (e) {
      _log.severe('Failed to cancel WorkManager tasks: $e');
    }
  }

  static Future<void> schedule(String? storagePath) async {
    try {
      _log.info('Starting schedule with storagePath: $storagePath');
      
      // WorkManager is enabled by default
      
      // Verify callback handle before proceeding
      final callback = PluginUtilities.getCallbackHandle(callbackDispatcher);
      if (callback == null) {
        _log.severe('Failed to get callback handle for callbackDispatcher - function may not be properly annotated');
        return;
      }
      
      _log.fine('Callback handle obtained: ${callback.toRawHandle()}');
      
      // Initialize workmanager with enhanced error handling
      try {
        // Defer initialization to prevent ANR
        await Future.delayed(Duration.zero);
        await Future.microtask(() {
          Workmanager().initialize(callbackDispatcher);
        }).timeout(const Duration(seconds: 5), onTimeout: () {
          throw TimeoutException('WorkManager initialization timeout');
        });
        _log.info('Workmanager initialized successfully');
      } catch (e) {
        _log.severe('Workmanager initialization failed: $e');
        return;
      }
      
      // Calculate delay and create unique task name
      final initialDelay = DateService().durationUntilDayChanged();
      final DateFormat formatter = DateFormat('yyyyMMdd.HHmm');
      final taskName = 'me.remem.app.update.${formatter.format(DateTime.now())}';
      
      _log.info('Scheduling task $taskName with delay: $initialDelay');
      
      // Register the task with safety checks
      try {
        await Future.microtask(() {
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
        }).timeout(const Duration(seconds: 3), onTimeout: () {
          throw TimeoutException('WorkManager task registration timeout');
        });
        
        _log.fine('HomeWidgetTask.schedule() completed - task will run in $initialDelay');
        _log.info('Task registration successful');
      } catch (e) {
        _log.severe('Task registration failed: $e');
      }
      
    } catch (e, stackTrace) {
      _log.severe('HomeWidgetTask.schedule() failed: $e');
      _log.severe('Stack trace: $stackTrace');
    }
  }

  static Future<bool> update(
      String taskName, Map<String, dynamic>? inputData) async {
    try {
      _log.fine('update() called with task: $taskName');
      
      // WorkManager is enabled and ready for background execution
      
      _log.fine('HomeWidgetTask.update()');
      _log.fine('taskName: $taskName');
      _log.fine('inputData: ${jsonEncode(inputData)}');
      var storagePath = inputData?['storagePath'] as String?;
      
      // If storagePath is null, try to get it directly in the isolate
      if (storagePath == null) {
        _log.warning('storagePath is null in inputData, attempting to retrieve it');
        try {
          final appDir = await getApplicationDocumentsDirectory();
          storagePath = appDir.path;
          _log.info('Retrieved storagePath in isolate: $storagePath');
        } catch (e) {
          _log.severe('Failed to retrieve storagePath: $e');
          return false;
        }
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
      _log.info('Starting background initialization');
      
      // Initialize logging first (safe in background isolate)
      setupLog();
      
      // Initialize HiveService (which handles Hive initialization) with extra safety checks
      _log.info('Initializing HiveService at path: $storagePath');
      
      try {
        var hive = HiveService();
        hive.init(storagePath);
        
        // Register HiveService singleton for Settings to use
        if (!I.isRegistered<HiveService>()) {
          I.registerSingleton<HiveService>(hive);
        }
        
        hive.registerAdditionalAdapter<Verse>(VerseAdapter(), 'Verse'); // #10
        _log.info('HiveService initialized and registered successfully');
      } catch (e) {
        _log.severe('HiveService initialization failed: $e');
        return false; // HiveService is critical for Settings to work
      }
      
      // Initialize Settings with timeout protection
      try {
        final settings = await Settings().init().timeout(
          const Duration(seconds: 10),
          onTimeout: () {
            _log.warning('Settings init timeout');
            throw TimeoutException('Settings initialization timeout', const Duration(seconds: 10));
          },
        );
        
        // Only register if not already registered (background isolate safety)
        if (!I.isRegistered<Settings>()) {
          I.registerSingleton<Settings>(settings);
        }
        _log.info('Settings initialized');
      } catch (e) {
        _log.severe('Settings init failed: $e');
        return false;
      }
      
      // Schedule next update with error handling
      try {
        await schedule(storagePath);
        _log.info('Next update scheduled');
      } catch (e) {
        _log.warning('Failed to schedule next update: $e');
        // Not critical, continue with update
      }
      
      // Update widget with timeout protection
      try {
        _log.info('Starting widget update');
        final updateResult = await HomeWidgetService()
            .updateFromStorage()
            .timeout(const Duration(seconds: 15), onTimeout: () {
          _log.warning('Widget update timeout after 15 seconds');
          return false;
        });
        
        _log.info('Widget update completed: $updateResult');
        return updateResult;
      } catch (e) {
        _log.severe('Widget update failed: $e');
        return false;
      }
      
    } catch (e, stackTrace) {
      _log.severe('Critical failure in _performUpdate: $e');
      _log.severe('Stack trace: $stackTrace');
      return false;
    }
  }
}
