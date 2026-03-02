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

  /// Localized streak description shared by streak button and scores screen.
  static String streakText(BuildContext ctx, StreakResult? streak,
      {required bool hasStreak, required bool isStale}) {
    if (!hasStreak) {
      return L10n.of(ctx).t8('Streak.day.none');
    }
    final streakMessage = L10n.of(ctx).t8(
        streak!.value == 1 ? 'Streak.day.first' : 'Streak.day.continued',
        ['${streak.value}']);
    final String stateMessage;
    if (!isStale) {
      stateMessage = L10n.of(ctx).t8('Streak.state.active');
    } else if (streak.talents > 0) {
      stateMessage = L10n.of(ctx).t8(
          streak.talents >= ScoreUtil.talentCap
              ? 'Talent.max'
              : streak.talents == 1
                  ? 'Talent.one'
                  : 'Talent.count',
          ['${streak.talents}']);
    } else {
      stateMessage = L10n.of(ctx).t8('Streak.state.stale');
    }
    return L10n.of(ctx).joinSentences(streakMessage, stateMessage);
  }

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
      final today = I<DateService>().today;
      final nineDaysAgo = today - 9;
      // Prune boundary: 49-day visible window + 6-day margin
      final pruneDate = today - ScoreUtil.pruneWindow;

      final currentStreak = await compute(  // get the streak before old scores are deleted
          ScoreUtil.getStreak, (scores: scores, today: today, pruneDate: pruneDate));
      // Aggregate all Scores except last 9 days
      final unmergedScores = await compute(
          transform<ScoreEntity, ScoreEntity>,
          TransformArgs<ScoreEntity, ScoreEntity>(
              items: scores,
              where: (score) =>
                  score.date <= nineDaysAgo &&
                  !ScoreUtil.preservedOnMerge.contains(score.vkey),
              map: (score) => score.copyWith(deleted: true)));
      final mergedDates = await compute(
          transform<ScoreEntity, LocalDate>,
          TransformArgs<ScoreEntity, LocalDate>(
              items: scores,
              where: (score) =>
                  score.date <= nineDaysAgo &&
                  score.vkey == ScoreUtil.vkeyTotal,
              map: (score) => score.date));
      final newTotals = <ScoreEntity>[];
      final dailyTotal = await compute(ScoreUtil.scoreDays, unmergedScores);
      for (var dayScore in dailyTotal.values) {
        if (!mergedDates.contains(dayScore.date)) {
          newTotals.add(ScoreEntity(
              accountId: scores[0].accountId,
              date: dayScore.date,
              vkey: ScoreUtil.vkeyTotal,
              change: dayScore.change));
        } else {
          _log.warning(
              'Total score for ${dayScore.date.formatIso()} already exists.');
        }
      }
      final updatedScores = [...unmergedScores, ...newTotals];
      if (currentStreak != null) {
        final oldDays = scores.where(
            (s) => s.vkey == ScoreUtil.vkeyDays && !s.deleted).toList();
        final oldTalents = scores.where(
            (s) => s.vkey == ScoreUtil.vkeyTalents && !s.deleted).toList();

        // Always delete existing talents anchors
        for (final t in oldTalents) {
          updatedScores.add(t.copyWith(deleted: true));
        }

        if (currentStreak.value > 0) {
          // Active streak: delete stale days within range, cap historical,
          // create combined anchor
          final streakStart = today - currentStreak.value - ScoreUtil.talentCap;
          final historical = <ScoreEntity>[];
          for (final d in oldDays) {
            if (d.date >= streakStart) {
              updatedScores.add(d.copyWith(deleted: true));
            } else {
              historical.add(d);
            }
          }

          // Cap historical at 7 records
          if (historical.length > 7) {
            final sorted = [...historical]
              ..sort((a, b) => a.change.compareTo(b.change));
            for (int i = 0; i < sorted.length - 7; i++) {
              updatedScores.add(sorted[i].copyWith(deleted: true));
            }
          }

          // Create combined anchor at pruneDate
          final snapshot = currentStreak.anchorSnapshot;
          if (snapshot != null) {
            final encoded = ScoreUtil.encodeCombined(
                snapshot.days, snapshot.talents, snapshot.counter);
            if (encoded >= 10) {
              updatedScores.add(ScoreEntity(
                vkey: ScoreUtil.vkeyTalents,
                date: pruneDate,
                change: encoded,
                accountId: scores[0].accountId,
              ));
            }
          }
        }

        // Always anchor broken streaks (works for both active and broken cases)
        for (final broken in currentStreak.brokenStreaks) {
          final alreadyAnchored = oldDays.any((d) =>
              d.date == broken.date && d.change == broken.change);
          if (!alreadyAnchored) {
            updatedScores.add(ScoreEntity(
              vkey: ScoreUtil.vkeyDays,
              date: broken.date,
              change: broken.change,
              accountId: scores[0].accountId,
            ));
          }
        }
      }

      // Prune old vkeyTotal beyond visible window (exempt top-7 high-score dates)
      final highScoreDates =
          ScoreUtil.highScores(scores).map((d) => d.date).toSet();
      final prunedTotals = scores
          .where((s) =>
              s.vkey == ScoreUtil.vkeyTotal &&
              !s.deleted &&
              s.date < pruneDate &&
              !highScoreDates.contains(s.date))
          .map((s) => s.copyWith(deleted: true))
          .toList();
      updatedScores.addAll(prunedTotals);

      return updatedScores;
    }
    return [];
  }

  /// Marks all scores on or before the cutoff date as deleted
  /// Returns a list of scores that were marked as deleted
  List<ScoreEntity> markOldScoresAsDeleted(
      List<ScoreEntity> scores, LocalDate cutoffDate) {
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
