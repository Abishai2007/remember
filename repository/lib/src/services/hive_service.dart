import 'dart:async';
import 'dart:ui';

import 'package:app_core/app_core.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:logging/logging.dart';

import '../../repository.dart';


/// Registers Hive adapters
/// Note: Since int keys are limited to 32 bit, convert them to String
///
class HiveService {
  static final _log = Logger('HiveService');
  
  void init(String path) {
    // Initialize regular Hive
    Hive.init(path);
    _registerHiveAdapters();
  }
  
  /// Register additional adapters that may be registered by other parts of the app
  void registerAdditionalAdapter<T>(TypeAdapter<T> adapter, String adapterName) {
    // Register for regular Hive
    _safeRegisterAdapter(() => Hive.registerAdapter<T>(adapter), adapterName, adapter.typeId);
  }
  
  /// Register all adapters for regular Hive
  void _registerHiveAdapters() {
    // Critical: Use try-catch to prevent registration conflicts
    _safeRegisterAdapter(() => Hive.registerAdapter<LocalDate>(LocalDateAdapter()), 'LocalDate', 0);
    _safeRegisterAdapter(() => Hive.registerAdapter<VerseEntity>(VerseEntityAdapter()), 'VerseEntity', 1);
    _safeRegisterAdapter(() => Hive.registerAdapter<TagEntity>(TagEntityAdapter()), 'TagEntity', 2);
    _safeRegisterAdapter(() => Hive.registerAdapter<AccountEntity>(AccountEntityAdapter()), 'AccountEntity', 3);
    _safeRegisterAdapter(() => Hive.registerAdapter<ScoreEntity>(ScoreEntityAdapter()), 'ScoreEntity', 4);
    _safeRegisterAdapter(() => Hive.registerAdapter<Locale>(LocaleAdapter()), 'Locale', 5);
    _safeRegisterAdapter(() => Hive.registerAdapter<Canon>(CanonAdapter()), 'Canon', 6);
    _safeRegisterAdapter(() => Hive.registerAdapter<FontType>(FontTypeAdapter()), 'FontType', 7);
    _safeRegisterAdapter(() => Hive.registerAdapter<VerseOrder>(VerseOrderAdapter()), 'VerseOrder', 8);
    _safeRegisterAdapter(() => Hive.registerAdapter<Color>(ColorAdapter()), 'Color', 9);
  }
  
  
  /// Safely register an adapter with error handling
  static void _safeRegisterAdapter(void Function() registerFunction, String adapterName, int typeId) {
    try {
      registerFunction();
    } catch (e) {
      // Adapter might already be registered - this is fine for restart scenarios
      _log.fine('Adapter $adapterName (typeId: $typeId) already registered or failed: $e');
    }
  }

  Future<Box<T>> getBox<T extends Entity>(String boxName) async {
    try {
      return await Hive.openBox<T>(boxName).timeout(
        TimeoutConstants.databaseOpenTimeout,
        onTimeout: () async {
          // Targeted recovery instead of nuclear Hive.close()
          await _recoverBox(boxName);
          throw TimeoutException(
            'Opening box $boxName timed out after ${TimeoutConstants.databaseOpenTimeout}. Recovery attempted.',
          );
        },
      );
    } catch (e) {
      if (e is TimeoutException) {
        // Already handled in timeout
        rethrow;
      }
      // Handle other Hive errors (corruption, etc.)
      _log.severe('Failed to open box $boxName', e);
      await _recoverBox(boxName);
      rethrow;
    }
  }

  /// Get generic Box for non-Entity types (e.g., String, int, Map)
  /// Used by Settings and other non-Entity storage
  Future<Box<T>> getGenericBox<T>(String boxName) async {
    try {
      return await Hive.openBox<T>(boxName).timeout(
        TimeoutConstants.databaseOpenTimeout,
        onTimeout: () async {
          // Targeted recovery instead of nuclear Hive.close()
          await _recoverBox(boxName);
          throw TimeoutException(
            'Opening generic box $boxName timed out after ${TimeoutConstants.databaseOpenTimeout}. Recovery attempted.',
          );
        },
      );
    } catch (e) {
      if (e is TimeoutException) {
        // Already handled in timeout
        rethrow;
      }
      // Handle other Hive errors (corruption, etc.)
      _log.severe('Failed to open generic box $boxName', e);
      await _recoverBox(boxName);
      rethrow;
    }
  }

  /// Get LazyBox for large collections to prevent loading all data into memory
  /// Used for entities that can be large: verses, scores, tags
  Future<LazyBox<T>> getLazyBox<T extends Entity>(String boxName) async {
    try {
      return await Hive.openLazyBox<T>(boxName).timeout(
        TimeoutConstants.databaseOpenTimeout,
        onTimeout: () async {
          // Targeted recovery instead of nuclear Hive.close()
          await _recoverBox(boxName);
          throw TimeoutException(
            'Opening lazy box $boxName timed out after ${TimeoutConstants.databaseOpenTimeout}. Recovery attempted.',
          );
        },
      );
    } catch (e) {
      if (e is TimeoutException) {
        // Already handled in timeout
        rethrow;
      }
      // Handle other Hive errors (corruption, etc.)
      _log.severe('Failed to open lazy box $boxName', e);
      await _recoverBox(boxName);
      rethrow;
    }
  }
  
  /// Get generic LazyBox for non-Entity types (e.g., String, int, Map)
  /// Memory efficient for large collections of simple data
  Future<LazyBox<T>> getGenericLazyBox<T>(String boxName) async {
    try {
      return await Hive.openLazyBox<T>(boxName).timeout(
        TimeoutConstants.databaseOpenTimeout,
        onTimeout: () async {
          // Targeted recovery instead of nuclear Hive.close()
          await _recoverBox(boxName);
          throw TimeoutException(
            'Opening generic lazy box $boxName timed out after ${TimeoutConstants.databaseOpenTimeout}. Recovery attempted.',
          );
        },
      );
    } catch (e) {
      if (e is TimeoutException) {
        // Already handled in timeout
        rethrow;
      }
      // Handle other Hive errors (corruption, etc.)
      _log.severe('Failed to open generic lazy box $boxName', e);
      await _recoverBox(boxName);
      rethrow;
    }
  }
  
  
  
  
  /// Targeted recovery for a specific box instead of global Hive.close()
  static Future<void> _recoverBox(String boxName) async {
    try {
      // Try to close just the problematic box if it's open
      if (Hive.isBoxOpen(boxName)) {
        final box = Hive.box(boxName);
        await box.close();
        _log.info('Closed problematic box: $boxName');
      }
      
      // Also check for LazyBox variant
      if (Hive.isBoxOpen(boxName)) {
        try {
          final lazyBox = Hive.lazyBox(boxName);
          await lazyBox.close();
          _log.info('Closed problematic lazy box: $boxName');
        } catch (e) {
          // Box might not be a LazyBox, continue
        }
      }
      
      // In extreme cases, could attempt: Hive.deleteFromDisk(boxName)
      // But we'll be conservative and just close for now
      
    } catch (e) {
      _log.warning('Box recovery failed for $boxName: $e');
    }
  }
  
}
