import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:logging/logging.dart';
import 'package:repository/repository.dart';
import 'package:app_core/app_core.dart';
import '../config/anr_prevention_config.dart';
import '../services/bible_service.dart';
import '../blocs/current_account/current_account.dart';

/// Manages deferred Hive box opening to prevent ANR during startup
/// 
/// Strategy:
/// 1. Critical boxes (Settings) open immediately during startup
/// 2. Large collections (verses, scores, tags) use LazyBox and are preloaded
///    in background after UI is ready
/// 3. Provides cache warming for frequently accessed data
class BoxManagerService {
  static final _log = Logger('BoxManagerService');
  
  bool _isPreloadingStarted = false;
  bool _isPreloadingComplete = false;
  bool _isPreloadingFailed = false;
  Future<void>? _activePreloadingTask;
  
  /// Resets the preloading state, allowing preloading to be retried.
  void resetPreloading() {
    _isPreloadingStarted = false;
    _isPreloadingComplete = false;
    _isPreloadingFailed = false;
    _activePreloadingTask = null;
  }

  /// Retries preloading if it previously failed.
  Future<void> retryPreloading() async {
    if (!_isPreloadingFailed) return;
    resetPreloading();
    await startBackgroundPreloading();
  }

  /// Start background preloading of boxes after UI is ready
  /// Uses LazyBox optimization for memory-efficient large collection access
  /// Call this after the initial screen is rendered
  Future<void> startBackgroundPreloading() async {
    if (_isPreloadingStarted) return;

    // Skip Hive preloading on web - web uses HTTP repositories
    if (kIsWeb) {
      _log.info('Skipping LazyBox preloading on web (uses HTTP repositories)');
      return;
    }

    _isPreloadingStarted = true;
    _isPreloadingFailed = false;
    
    _log.info('Starting background LazyBox preloading for ANR prevention');
    
    _activePreloadingTask = _performPreloading();
    await _activePreloadingTask;
  }
  
  Future<void> _performPreloading() async {
    try {
      // Preload in order of importance/frequency of access
      await _preloadVerses();
      await _preloadTags(); 
      await _preloadScores(); // Scores last as they're the largest
      await _preloadBibleService(); // Warm up BibleService for flashcard menu
      
      _isPreloadingComplete = true;
      _log.info('Background preloading completed');
    } catch (e, st) {
      _log.severe('Background preloading failed', e, st);
      _isPreloadingFailed = true;
      _isPreloadingComplete = false;
      rethrow;
    } finally {
      _activePreloadingTask = null;
    }
  }
  
  /// Preload verses using LazyBox for memory-efficient access
  /// This opens the LazyBox and loads keys into memory for fast access
  Future<void> _preloadVerses() async {
    try {
      final repo = I<EntitiesRepositoryHive<VerseEntity>>();
      // Access repository to initialize LazyBox for memory-efficient storage
      final sampleVerses = await repo.readList().timeout(
        TimeoutConstants.repositoryReadTimeout,
        onTimeout: () {
          _log.warning('Verses preload timed out after ${TimeoutConstants.repositoryReadTimeout}');
          return <VerseEntity>[];
        },
      );
      _log.fine('Verses LazyBox preloaded - ${sampleVerses.length} verses available');
    } catch (e) {
      _log.warning('Failed to preload verses: $e');
    }
  }
  
  /// Preload tags using LazyBox for memory-efficient access
  Future<void> _preloadTags() async {
    try {
      final repo = I<EntitiesRepositoryHive<TagEntity>>();
      final sampleTags = await repo.readList().timeout(
        TimeoutConstants.repositoryReadTimeout,
        onTimeout: () {
          _log.warning('Tags preload timed out after ${TimeoutConstants.repositoryReadTimeout}');
          return <TagEntity>[];
        },
      );
      _log.fine('Tags LazyBox preloaded - ${sampleTags.length} tags available');
    } catch (e) {
      _log.warning('Failed to preload tags: $e');
    }
  }
  
  /// Preload scores using LazyBox for memory-efficient access
  /// Scores are potentially the largest collection
  Future<void> _preloadScores() async {
    try {
      final repo = I<EntitiesRepositoryHive<ScoreEntity>>();
      // Initialize LazyBox without reading all data into memory
      final sampleScores = await repo.readList().timeout(
        TimeoutConstants.repositoryReadTimeout,
        onTimeout: () {
          _log.warning('Scores preload timed out after ${TimeoutConstants.repositoryReadTimeout}');
          return <ScoreEntity>[];
        },
      );
      _log.fine('Scores LazyBox preloaded - ${sampleScores.length} scores available');
    } catch (e) {
      _log.warning('Failed to preload scores: $e');
    }
  }
  
  /// Preload BibleService for better flashcard menu performance
  /// This warms up the BibleService with the current user's language
  Future<void> _preloadBibleService() async {
    try {
      final currentAccount = I<CurrentAccount>();
      final languageCode = currentAccount.language.languageCode;
      if (languageCode.isNotEmpty) {
        _log.info('Background BibleService warm-up START for language: $languageCode');
        await I<BibleService>().init(currentAccount.language).timeout(
          const Duration(seconds: 10),
          onTimeout: () {
            _log.warning('BibleService warm-up timed out after 10 seconds');
          },
        );
        _log.info('Background BibleService warm-up completed');
      }
    } catch (e) {
      _log.warning('Failed to warm up BibleService: $e');
      // Non-critical failure - don't rethrow
    }
  }
  
  /// Get preloading status for debugging
  Map<String, dynamic> getPreloadingStatus() {
    return {
      'started': _isPreloadingStarted,
      'completed': _isPreloadingComplete,
      'failed': _isPreloadingFailed,
      'config': AnrPreventionConfig.getConfigSummary(),
    };
  }
  
  /// Force immediate preloading (for testing)
  Future<void> forcePreload() async {
    // Wait for any active preloading to complete first
    if (_activePreloadingTask != null) {
      _log.info('Waiting for active preloading to complete before forcing new preload');
      await _activePreloadingTask;
    }
    
    _isPreloadingStarted = false;
    _isPreloadingComplete = false;
    await startBackgroundPreloading();
  }
}