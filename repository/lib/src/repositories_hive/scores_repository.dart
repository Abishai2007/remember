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
    final box = await I<HiveService>()
        .getBox<ScoreEntity>(repositoryKey(entityType, id: accountId));
    final lastScoreDate = (box.getAt(box.length - 1))?.date;
    if (lastScoreDate != null && lastScoreDate < I<DateService>().today) {
      final obsoleteScoreKeys = await compute(ScoreUtil.obsoleteScoreKeys,
          (today: I<DateService>().today, allScores: box.values.toList()));
      _log.fine(
          '$runtimeType._scorePurge($accountId): ${obsoleteScoreKeys.length} obsoleteScoreKeys');
      await box.deleteAll(obsoleteScoreKeys);
    }
  }
}
