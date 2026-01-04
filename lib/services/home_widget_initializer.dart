import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';
import 'package:logging/logging.dart';
import 'package:path_provider/path_provider.dart';
import 'package:remem_me/config/anr_prevention_config.dart';
import 'package:remem_me/update_home_widget_task.dart';

/// Simplified HomeWidget initialization utility to prevent Impeller surface allocation conflicts
/// 
/// This class provides a minimal, focused fix for the CreatePixelBufferSurface crashes
/// by ensuring HomeWidget initialization happens after Flutter engine stabilization.
class HomeWidgetInitializer {
  static final _log = Logger('HomeWidgetInitializer');
  
  /// Initialize HomeWidget with deferred timing to prevent Impeller crashes
  /// 
  /// Returns true if initialization succeeded, false if it failed.
  /// The core fix is the 500ms delay to prevent surface allocation conflicts.
  static Future<bool> initializeDeferred() async {
    _log.info('Starting deferred HomeWidget initialization');
    
    if (kIsWeb) {
      _log.info('Skipping HomeWidget initialization on web platform');
      return true;
    }
    
    // Critical delay to prevent Impeller surface allocation conflicts (core fix)
    await Future.delayed(const Duration(milliseconds: 500));
    
    // iOS feature flag short-circuit - treat disabled as success, not failure
    if (Platform.isIOS && !AnrPreventionConfig.enableIosHomeWidgets) {
      _log.info('iOS HomeWidget functionality disabled via feature flag');
      return true;
    }
    
    // Try initialization once, then retry once if it fails
    for (int attempt = 1; attempt <= 2; attempt++) {
      try {
        await _performInitialization();
        _log.info('HomeWidget initialization successful on attempt $attempt');
        return true;
        
      } catch (e, stackTrace) {
        _log.warning('HomeWidget initialization failed on attempt $attempt: $e');
        
        if (attempt < 2) {
          _log.info('Retrying HomeWidget initialization in 2 seconds');
          await Future.delayed(const Duration(seconds: 2));
        } else {
          _log.severe('HomeWidget initialization failed after 2 attempts', e, stackTrace);
        }
      }
    }
    
    // All attempts failed - app continues without HomeWidget functionality
    _log.info('App functionality remains unaffected by HomeWidget initialization failure');
    return false;
  }
  
  /// Perform the actual HomeWidget initialization logic
  static Future<void> _performInitialization() async {
    String? storagePath;
    if (!kIsWeb) {
      var appDir = await getApplicationDocumentsDirectory();
      storagePath = appDir.path;
    }

    // Initialize home widget functionality based on platform
    if (Platform.isAndroid) {
      await HomeWidgetTask.schedule(storagePath);
      _log.fine('Android HomeWidgetTask scheduled successfully');
    } else if (Platform.isIOS) {
      // Set up home widget App Group ID before WorkManager initialization
      HomeWidget.setAppGroupId('group.me.remem.app');
      await HomeWidgetTask.schedule(storagePath);
      _log.fine('iOS HomeWidgetTask scheduled successfully');
    } else {
      // Explicit handling for unsupported platforms
      _log.warning('HomeWidget initialization attempted on unsupported platform: ${Platform.operatingSystem}');
    }
  }
}