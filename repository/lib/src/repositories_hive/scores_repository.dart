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
    final lastScoreDate =
        box.isEmpty ? null : (box.getAt(box.length - 1))?.date;
    if (lastScoreDate != null && lastScoreDate < DateService().today) {
      // Delete all obsolete Scores
      final obsoleteScoreKeys =
          await compute(ScoreUtil.obsoleteScoreKeys, box.values.toList());
      _log.fine(
          '$runtimeType._scorePurge($accountId): ${obsoleteScoreKeys.length} obsoleteScoreKeys');
      await box.deleteAll(obsoleteScoreKeys);

      // Aggregate all Scores except last 9 days
      final scores = await compute(
          transform<ScoreEntity, ScoreEntity>,
          TransformArgs<ScoreEntity, ScoreEntity>(
              items: box.values,
              where: (score) =>
                  score.date <= DateService().today - 9 &&
                  score.vkey != 'total'));
      final existing = await compute(
          transform<ScoreEntity, LocalDate>,
          TransformArgs<ScoreEntity, LocalDate>(
              items: box.values,
              where: (score) =>
                  score.date <= DateService().today - 9 &&
                  score.vkey == 'total',
              map: (score) => score.date));
      final dailyTotal = await compute(ScoreUtil.scoreDays, scores);
      await box.deleteAll(scores.map((score) => score.id.toString()));
      for (var dayScore in dailyTotal.values) {
        if (!existing.contains(dayScore.date)) {
          final entity = ScoreEntity(
              accountId: accountId,
              date: dayScore.date,
              vkey: 'total',
              change: dayScore.change,
              modified: 0); // preventing synchronization
          box.put(entity.id.toString(), entity);
        } else {
          _log.warning(
              'Total score for ${dayScore.date.formatIso()} already exists.');
        }
      }
    }
  }
}
