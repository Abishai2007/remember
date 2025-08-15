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
      
      // Get the last score to check date using incremental key processing
      String? lastKey;
      for (final key in lazyBox.keys) {
        lastKey = key.toString(); // Keep updating to get the last key
      }
      
      final lastScore = lastKey != null ? await lazyBox.get(lastKey) : null;
      final lastScoreDate = lastScore?.date;
      
      if (lastScoreDate != null && lastScoreDate < I<DateService>().today) {
        // Read all scores incrementally for compute operation
        final allScores = <ScoreEntity>[];
        int processed = 0;
        const yieldInterval = 100; // Yield every 100 items for purge operation
        
        for (final key in lazyBox.keys) {
          // Yield control periodically during expensive purge operation
          if (processed % yieldInterval == 0) {
            await Future.delayed(Duration.zero);
          }
          
          final score = await lazyBox.get(key);
          if (score != null) allScores.add(score);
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
}
