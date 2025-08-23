import 'dart:async';
import 'dart:convert';
import 'dart:ui';
import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:hive_ce_flutter/adapters.dart';
import 'package:home_widget/home_widget.dart';
import 'package:logging/logging.dart';
import 'package:path_provider/path_provider.dart';
import 'package:repository/repository.dart';
import 'package:workmanager/workmanager.dart';

import 'blocs/blocs.dart';
import 'config/config.dart';
import 'models/verse.dart';
import 'services/home_widget_service.dart';


/// Used for Background Updates using Workmanager Plugin
/// Critical: This function runs in a separate isolate and must be top-level
/// IMPORTANT: This function must be minimal and resilient to isolate issues
@pragma('vm:entry-point')
void callbackDispatcher() {
  try {
    debugPrint('WorkManager: callbackDispatcher invoked');
    
    // Ensure Flutter binding is initialized for background isolate
    WidgetsFlutterBinding.ensureInitialized();
    
    // Basic workmanager execution with minimal dependencies
    Workmanager().executeTask((taskName, inputData) async {
      debugPrint('WorkManager: Task execution started: $taskName');
      
      try {
        // Basic safety check
        if (taskName.isEmpty || inputData == null) {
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
      
      // Platform-specific background task handling
      if (Platform.isAndroid) {
        await _scheduleAndroidWorkManager(storagePath);
      } else if (Platform.isIOS) {
        await _scheduleIOSBackgroundUpdates(storagePath);
      } else {
        _log.info('Background tasks not supported on this platform');
        return;
      }
      
    } catch (e, stackTrace) {
      _log.severe('HomeWidgetTask.schedule() failed: $e');
      _log.severe('Stack trace: $stackTrace');
    }
  }

  static Future<void> _scheduleAndroidWorkManager(String? storagePath) async {
    _log.info('Setting up Android WorkManager background tasks');
    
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
    } on PlatformException catch (e) {
      if (e.message?.contains('channel-error') ?? false) {
        _log.warning('WorkManager platform channel not available - likely running in background isolate');
        _log.info('Skipping WorkManager scheduling in background context');
        return;
      }
      _log.severe('Workmanager initialization failed with platform error: $e');
      return;
    } catch (e) {
      _log.severe('Workmanager initialization failed: $e');
      return;
    }
      
    // Calculate delay until 2:01am
    final initialDelay = DateService().durationUntilDayChanged();
    
    _log.info('Scheduling daily widget update task with initial delay: $initialDelay');
    
    // Cancel any existing tasks before registering new one
    // Note: cancelAll() is Android-only functionality. Future iOS implementation
    // will need platform-specific cancellation approach using cancelByUniqueName()
    await cancelAllTasks();
    
    // Generate unique task ID to prevent conflicts and eliminate race conditions
    // This approach eliminates the need for timing delays after cancellation
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final uniqueTaskId = 'widget-update-$timestamp';
    
    // Use OneTimeWorkRequest with self-rescheduling to avoid JobScheduler deferral issues
    // Periodic tasks are subject to TIMING_DELAY constraints that cause 43+ hour delays
    try {
      await Future.microtask(() async {
        await Workmanager().registerOneOffTask(
          uniqueTaskId,          // Unique task ID prevents conflicts
          'widgetUpdate',        // Task name
          initialDelay: initialDelay,
          inputData: {
            'storagePath': storagePath,
            'isRescheduling': true, // Flag to indicate this should reschedule itself
          },
          constraints: Constraints(
            // No network constraint - widget updates are purely local operations
            requiresBatteryNotLow: false,
            requiresCharging: false,
            requiresDeviceIdle: false,
            requiresStorageNotLow: false,
          ),
        );
      }).timeout(const Duration(seconds: 3), onTimeout: () {
        throw TimeoutException('WorkManager task registration timeout');
      });
      
      _log.fine('Android WorkManager setup completed - one-time task will run at 2:01am and reschedule itself, first run in $initialDelay');
      _log.info('Android WorkManager one-time task registration successful (self-rescheduling)');
    } on PlatformException catch (e) {
      if (e.message?.contains('channel-error') ?? false) {
        _log.warning('WorkManager platform channel not available for task registration');
        return;
      }
      _log.severe('Android WorkManager task registration failed with platform error: $e');
    } catch (e) {
      _log.severe('Android WorkManager task registration failed: $e');
    }
  }

  static Future<void> _scheduleIOSBackgroundUpdates(String? storagePath) async {
    _log.info('Setting up iOS background widget updates');
    
    try {
      // iOS background updates rely on the system background fetch
      // and the plugin registration setup in AppDelegate.swift
      
      // Note: iOS WorkManager implementation cannot use cancelAll() (Android-only)
      // iOS cancellation must be done per-task using cancelByUniqueName()
      // TODO: Re-enable the following code when iOS widget is implemented
      // Currently iOS widget is not implemented, so WorkManager is disabled on iOS
      
      // // Wait a bit for the App Group to be properly set in app.dart
      // await Future.delayed(Duration(milliseconds: 100));
      
      // // Save configuration for background updates
      // try {
      //   await HomeWidget.saveWidgetData<String>('backgroundStoragePath', storagePath ?? '');
      //   _log.info('iOS background storage path saved successfully');
      // } catch (e) {
      //   _log.warning('Failed to save iOS background storage path: $e');
      //   // Continue without saving the path
      // }
      
      // // Register the background callback for WorkManager on iOS
      // // This will be used when the system triggers background fetch
      // try {
      //   await Workmanager().initialize(callbackDispatcher);
      //   _log.info('iOS WorkManager callback registered successfully');
      // } catch (e) {
      //   _log.warning('iOS WorkManager callback registration failed: $e');
      //   // Continue - the system background fetch should still work
      // }
      
      // // Trigger an immediate widget update to test the setup
      // try {
      //   await HomeWidget.updateWidget(
      //     name: 'StackWidgetProvider',
      //     androidName: 'StackWidgetProvider',
      //     iOSName: 'StackWidget',
      //     qualifiedAndroidName: 'me.remem.app.StackWidgetProvider',
      //   );
      //   _log.info('iOS widget immediate update triggered successfully');
      // } catch (e) {
      //   _log.warning('iOS widget immediate update failed: $e');
      // }
      
      _log.info('iOS background updates configured - relies on system background fetch (2 hour intervals)');
      _log.info('Background fetch interval set to 2 hours in AppDelegate.swift');
      _log.info('WorkManager disabled on iOS until widget is implemented');
      
    } catch (e) {
      _log.severe('iOS background update setup failed: $e');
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
      final isTest = inputData?['isTest'] as bool? ?? false;
      
      if (isTest) {
        _log.info('Running TEST background update task');
      }
      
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
        _performUpdate(storagePath, inputData),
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
  
  static Future<bool> _performUpdate(String storagePath, Map<String, dynamic>? inputData) async {
    try {
      _log.info('Starting background widget refresh');
      
      // Initialize logging first (safe in background isolate)
      setupLog();
      
      // Log timestamp to SharedPreferences for debugging
      try {
        final timestamp = DateTime.now().toIso8601String();
        await HomeWidget.saveWidgetData<String>('lastBackgroundUpdate', timestamp);
        _log.info('Logged background update timestamp: $timestamp');
      } catch (e) {
        _log.warning('Failed to log timestamp: $e');
      }
      
      // Self-reschedule the one-time task for next day to avoid JobScheduler deferral issues
      final shouldReschedule = inputData?['isRescheduling'] as bool? ?? false;
      if (shouldReschedule && Platform.isAndroid) {
        try {
          final nextDelay = DateService().durationUntilDayChanged();
          _log.info('Rescheduling next widget update task for: $nextDelay');
          
          // Generate unique task ID for next day's job
          final timestamp = DateTime.now().millisecondsSinceEpoch;
          final uniqueTaskId = 'widget-update-$timestamp';
          
          await Workmanager().registerOneOffTask(
            uniqueTaskId,
            'widgetUpdate',
            initialDelay: nextDelay,
            inputData: inputData, // Preserve the same input data including rescheduling flag
            constraints: Constraints(
              // No network constraint - widget updates are purely local operations
              requiresBatteryNotLow: false,
              requiresCharging: false,
              requiresDeviceIdle: false,
              requiresStorageNotLow: false,
            ),
          );
          
          _log.info('Successfully rescheduled widget update for next day');
        } catch (e) {
          _log.severe('Failed to reschedule widget update task: $e');
          // Continue with widget update even if rescheduling fails
        }
      }
      
      // Initialize Hive and update widget from stored data
      try {
        _log.info('Initializing Hive for background widget update');
        HiveService().init(storagePath);
        Hive.registerAdapter<Verse>(VerseAdapter()); // Required for Verse storage
        I.registerSingleton<Settings>(await Settings().init());
        I.registerSingleton<CurrentAccount>(CurrentAccount()); // Required for widget service
        
        _log.info('Updating widget from stored data');
        final updateResult = await HomeWidgetService().updateFromStorage();
        
        _log.info('Widget update from storage completed: $updateResult');
        return updateResult;
      } on MissingPluginException catch (e) {
        _log.warning('Widget plugin not available in background isolate: $e');
        _log.info('Background task completed successfully (widget update skipped)');
        // Return true because the task itself succeeded, even if widget update failed
        // The main app will update the widget when it runs
        return true;
      } on PlatformException catch (e) {
        _log.warning('Platform-specific widget error: $e');
        _log.info('Background task completed (platform limitation)');
        // Return true for platform limitations (like simulator)
        return true;
      } catch (e, stackTrace) {
        _log.severe('Unexpected widget update error: $e');
        _log.severe('Stack trace: $stackTrace');
        // Try fallback widget refresh without data update
        try {
          _log.info('Attempting fallback widget refresh');
          final fallbackResult = await HomeWidget.updateWidget(
            name: 'StackWidgetProvider',
            androidName: 'StackWidgetProvider',
            iOSName: 'StackWidget',
            qualifiedAndroidName: 'me.remem.app.StackWidgetProvider',
          );
          return fallbackResult ?? false;
        } catch (fallbackError) {
          _log.severe('Fallback widget refresh also failed: $fallbackError');
          return true; // Return true to prevent task retry loops
        }
      }
      
    } catch (e, stackTrace) {
      _log.severe('Critical failure in _performUpdate: $e');
      _log.severe('Stack trace: $stackTrace');
      return false;
    }
  }
}
