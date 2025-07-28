import 'package:logging/logging.dart';
import 'package:repository/repository.dart';
import 'package:app_core/app_core.dart';
import '../config/anr_prevention_config.dart';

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
  /// Supports LazyBox and IsolatedHive based on configuration
  /// Call this after the initial screen is rendered
  Future<void> startBackgroundPreloading() async {
    if (_isPreloadingStarted) return;
    _isPreloadingStarted = true;
    _isPreloadingFailed = false;
    
    final preloadingType = AnrPreventionConfig.enableIsolatedHive ? 'IsolatedHive' : 'LazyBox';
    _log.info('Starting background $preloadingType preloading for ANR prevention');
    
    _activePreloadingTask = _performPreloading();
    await _activePreloadingTask;
  }
  
  Future<void> _performPreloading() async {
    try {
      // Preload in order of importance/frequency of access
      await _preloadVerses();
      await _preloadTags(); 
      await _preloadScores(); // Scores last as they're the largest
      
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
  
  /// Preload verses LazyBox by accessing a small sample
  /// This opens the box and loads keys into memory
  Future<void> _preloadVerses() async {
    try {
      final repo = I<EntitiesRepositoryHive<VerseEntity>>();
      // Just check if any verses exist - this opens the LazyBox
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
  
  /// Preload tags LazyBox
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
  
  /// Preload scores LazyBox (potentially the largest)
  Future<void> _preloadScores() async {
    try {
      final repo = I<EntitiesRepositoryHive<ScoreEntity>>();
      // For scores, just open the box without reading all data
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