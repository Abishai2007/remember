import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';
import 'package:repository/repository.dart';

class ScoresRepositoryHive extends EntitiesRepositoryHive<ScoreEntity>
    implements ScoresRepository {
  static final _log = Logger('ScoresRepositoryHive');
  static final ScoresRepositoryHive _instance =
      ScoresRepositoryHive._internal();
  @override
  final Type entityType = ScoreEntity;
  
  /// Use LazyBox for scores as they can be very large collections
  @override
  bool get useLazyBox => true;
  

  factory ScoresRepositoryHive() {
    return _instance;
  }

  ScoresRepositoryHive._internal() : super();

  @override
  Future<List<ScoreEntity>> updateList(List<ScoreEntity> entities) async {
    entities = await super.updateList(entities);
    if (entities.isNotEmpty && !entities[0].deleted) {
      scorePurge(entities[0].accountId!);
    }
    return entities;
  }

  @override
  List<ScoreEntity> sample({int? accountId}) {
    return [];
  }

  @visibleForTesting
  Future<void> scorePurge(int accountId) async {
    final boxName = repositoryKey(entityType, id: accountId);
    
    if (useLazyBox) {
      final lazyBox = await I<HiveService>().getLazyBox<ScoreEntity>(boxName);
      if (lazyBox.isEmpty) return;
      
      // Optimized: Get last key efficiently without full iteration
      final keys = lazyBox.keys;
      if (keys.isEmpty) return;
      
      final lastKey = keys.last.toString();
      final lastScore = await lazyBox.get(lastKey);
      final lastScoreDate = lastScore?.date;
      
      // Early termination: Only proceed if purge is needed
      if (lastScoreDate == null || lastScoreDate >= I<DateService>().today) {
        return; // No purge needed - most common case
      }
      
      // Streaming approach: Process scores with memory-efficient batching
      final allScores = <ScoreEntity>[];
      int processed = 0;
      const yieldInterval = 100; // Yield every 100 items for purge operation
      const memoryBatchSize = 500; // Process in batches to manage memory usage
      
      for (final key in keys) {
        // Yield control periodically during expensive purge operation
        if (processed % yieldInterval == 0) {
          await Future.delayed(Duration.zero);
        }
        
        try {
          final score = await lazyBox.get(key);
          if (score != null) {
            allScores.add(score);
            
            // Memory management: If batch is large, consider processing partial data
            // For now, we keep all scores as ScoreUtil.obsoleteScoreKeys needs complete dataset
            // Future optimization: Implement streaming version of obsoleteScoreKeys
            if (allScores.length >= memoryBatchSize && processed % memoryBatchSize == 0) {
              // Optional: Log progress for large datasets
              _log.fine('ScorePurge progress: $processed/${keys.length} keys processed');
            }
          }
        } catch (e) {
          // Skip corrupted entries and continue processing
          _log.warning('Failed to read score with key $key during purge: $e');
        }
        processed++;
      }
      
      final obsoleteScoreKeys = await compute(ScoreUtil.obsoleteScoreKeys,
          (today: I<DateService>().today, allScores: allScores));
      _log.fine(
          '$runtimeType._scorePurge($accountId): ${obsoleteScoreKeys.length} obsoleteScoreKeys');
      await lazyBox.deleteAll(obsoleteScoreKeys);
    }
  }
}
