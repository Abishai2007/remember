import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:logging/logging.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/text_service.dart';
import 'package:repository/repository.dart';

import '../blocs/current_account/current_account.dart';

class ScoreService {
  static final _log = Logger('ScoreService');
  static final ScoreService _instance = ScoreService._internal();

  factory ScoreService() {
    return _instance;
  }

  ScoreService._internal();

  int numActive(List<Verse> verses) {
    return verses.where((verse) => verse.due == null).toList().length;
  }

  int numDue(List<Verse> verses) {
    return verses.where((verse) => verse.due != null).toList().length;
  }

  int totalScore(List<int> scores) {
    return scores.fold(0, (prev, element) => prev + element);
  }

  int todayScore(List<ScoreEntity> scores) {
    return scores
        .where((score) => score.date == I<DateService>().today)
        .fold<int>(0, (acc, score) => acc + score.change);
  }

  List<int> scoreLevels(List<Verse> verses) {
    final result = <int?>[];
    for (var verse in verses) {
      if (verse.level < 1) continue; // CONTINUE
      final change = TextService().countWordsOfText(verse.passage);
      if (verse.level > result.length) result.length = verse.level;
      if (result[verse.level - 1] == null) {
        result[verse.level - 1] = change;
      } else {
        result[verse.level - 1] = result[verse.level - 1]! + change;
      }
    }
    return result.map((value) => value ?? 0).toList();
  }

  Map<String, DayScore> rangeDays(Map<String, DayScore> scores, int length) {
    var date = I<DateService>().today - length;
    final result = <String, DayScore>{};
    for (int i = 0; i <= length; i++) {
      final key = date.formatIso();
      result[key] = DayScore(date, scores[key]?.change ?? 0);
      date = date + 1;
    }
    return result;
  }

  Map<String, WeekScore> rangeWeeks(Map<String, WeekScore> scores, int length) {
    var date = I<DateService>().today.startOfWeek() - (length * 7);
    final result = <String, WeekScore>{};
    for (int i = 0; i <= length; i++) {
      final key = date.formatIso();
      result[key] = WeekScore(date, scores[key]?.change ?? 0);
      date = date + 7; // Move to next week
    }
    return result;
  }

  Future<bool> goalReached(List<ScoreEntity> scores, LocalDate today) async {
    final goal = I<CurrentAccount>().dailyGoal;
    final args = HasReachedGoalArgs(scores, today, goal);
    return await compute(ScoreUtil.hasReachedGoal, args);
  }

  void showGoalReachedMessage() {
    I<MessageService>().show(SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
            side: const BorderSide(color: Flat.amber, width: 1)),
        content: Builder(builder: (ctx) {
          return Text(
            L10n.of(ctx).t8('Scores.goal.message'),
            style: const TextStyle(fontSize: 16),
          );
        })));
  }

  Future<List<ScoreEntity>> mergeScores(
      {required List<ScoreEntity> scores}) async {
    if (scores.isNotEmpty &&
        (scores[scores.length - 1]).date < I<DateService>().today) {
      final nineDaysAgo = I<DateService>().today - 9;
      final currentStreak = await compute(  // get the streak before old scores are deleted
          ScoreUtil.getStreak, (scores: scores, today: I<DateService>().today));
      // Aggregate all Scores except last 9 days
      final unmergedScores = await compute(
          transform<ScoreEntity, ScoreEntity>,
          TransformArgs<ScoreEntity, ScoreEntity>(
              items: scores,
              where: (score) =>
                  score.date <= nineDaysAgo &&
                  !['total'].contains(score.vkey), // 'days' streaks get deleted
              map: (score) => score.copyWith(deleted: true)));
      final mergedDates = await compute(
          transform<ScoreEntity, LocalDate>,
          TransformArgs<ScoreEntity, LocalDate>(
              items: scores,
              where: (score) =>
                  score.date <= nineDaysAgo && score.vkey == 'total',
              map: (score) => score.date));
      final newTotals = <ScoreEntity>[];
      final dailyTotal = await compute(ScoreUtil.scoreDays, unmergedScores);
      for (var dayScore in dailyTotal.values) {
        if (!mergedDates.contains(dayScore.date)) {
          newTotals.add(ScoreEntity(
              accountId: scores[0].accountId,
              date: dayScore.date,
              vkey: 'total',
              change: dayScore.change));
        } else {
          _log.warning(
              'Total score for ${dayScore.date.formatIso()} already exists.');
        }
      }
      final updatedScores = [...unmergedScores, ...newTotals];
      if (currentStreak != null && currentStreak.value > 9) {
        // Create a new streak entity with reduced count
        updatedScores.add(ScoreEntity(
          vkey: 'days',
          date: currentStreak.date - 9,
          change: currentStreak.value - 9,
          accountId: scores[0].accountId,
        ));
      }
      return updatedScores;
    }
    return [];
  }

  /// Marks all scores on or before the cutoff date as deleted
  /// Returns a list of scores that were marked as deleted
  Future<List<ScoreEntity>> markOldScoresAsDeleted(
      List<ScoreEntity> scores, LocalDate cutoffDate) async {
    final scoresToDelete = scores
        .where((score) => score.date.compareTo(cutoffDate) <= 0)
        .toList();
    
    if (scoresToDelete.isEmpty) {
      return [];
    }
    
    // Mark scores as deleted
    final deletedScores = scoresToDelete
        .map((score) => score.copyWith(deleted: true))
        .toList();
    
    return deletedScores;
  }
}
