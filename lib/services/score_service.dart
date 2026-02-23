import 'dart:math' show min;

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
      final nineDaysAgo = I<DateService>().today - 9;
      // Prune boundary: 49-day visible window + 6-day margin
      final pruneDate = I<DateService>().today - 55;

      final currentStreak = await compute(  // get the streak before old scores are deleted
          ScoreUtil.getStreak, (scores: scores, today: I<DateService>().today));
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
      if (currentStreak != null && currentStreak.value > 9) {
        // Delete only the most recent days anchor (being replaced).
        // Older days from broken streaks are preserved as milestones.
        final oldDays = scores.where(
            (s) => s.vkey == ScoreUtil.vkeyDays && !s.deleted).toList();
        if (oldDays.isNotEmpty) {
          // oldDays preserves scores' ascending date order
          // (ScoresBloc.toSorted), so .last is the most recent anchor.
          updatedScores.add(oldDays.last.copyWith(deleted: true));
          // Cap historical records: keep at most 6 historical + 1 new = 7 total
          final historical = oldDays.sublist(0, oldDays.length - 1);
          if (historical.length > 6) {
            final sorted = [...historical]..sort((a, b) => a.change.compareTo(b.change));
            for (int i = 0; i < sorted.length - 6; i++) {
              updatedScores.add(sorted[i].copyWith(deleted: true));
            }
          }
        }

        // Detect anchor ceiling: when prunedDays > 0 (server-injected anchor
        // with large invisible history), getStreak returns exactly
        // anchor.change — the streak can never grow past it. Increment by 1
        // so the streak grows each day mergeScores runs.
        // Safety: normal users have prunedDays ≤ 0, so getStreak computes
        // fresh and returns > oldAnchor. The == check only matches ceilings.
        // Edge case: if a streak broke and rebuilt to the exact same anchor
        // value, this would over-count by 1 — acceptable given the extreme
        // unlikelihood and trivial consequence.
        int streakChange = currentStreak.value;
        if (oldDays.isNotEmpty &&
            currentStreak.value == oldDays.last.change) {
          streakChange = oldDays.last.change + 1;
        }

        // Compute talents at prune boundary. Counter is encoded in the
        // talents.change value so anchors can be placed at a fixed date.
        final talentResult = _computeMergeTalents(
          scores: scores,
          anchorDate: pruneDate,
        );
        updatedScores.add(ScoreEntity(
          vkey: ScoreUtil.vkeyDays,
          date: pruneDate,
          change: streakChange,
          accountId: scores[0].accountId,
        ));
        updatedScores.add(ScoreEntity(
          vkey: ScoreUtil.vkeyTalents,
          date: pruneDate,
          change: ScoreUtil.encodeTalents(
              talentResult.talents, talentResult.counter),
          accountId: scores[0].accountId,
        ));
      }
      // If streak broke: old days records are preserved (historical milestones)

      // Prune old vkeyTotal beyond visible window
      final prunedTotals = scores
          .where((s) => s.vkey == ScoreUtil.vkeyTotal && !s.deleted && s.date < pruneDate)
          .map((s) => s.copyWith(deleted: true))
          .toList();
      updatedScores.addAll(prunedTotals);

      return updatedScores;
    }
    return [];
  }

  /// Walk merged scores forward to compute talent count and last event date.
  static ({int talents, int counter}) _computeMergeTalents({
    required List<ScoreEntity> scores,
    required LocalDate anchorDate,
  }) {
    // Find existing anchors
    LocalDate? existingTalentsDate;
    int existingTalentsChange = -1;
    LocalDate? daysAnchor;
    int daysChange = 0;

    for (final s in scores) {
      if (s.vkey == ScoreUtil.vkeyTalents && !s.deleted) {
        existingTalentsDate = s.date;
        existingTalentsChange = s.change;
      } else if (s.vkey == ScoreUtil.vkeyDays && !s.deleted) {
        daysAnchor = s.date;
        daysChange = s.change;
      }
    }

    // Collect active dates in merged region (up to anchor boundary)
    final activeDates = <LocalDate>{};
    for (final s in scores) {
      if (!s.deleted &&
          !ScoreUtil.anchorVkeys.contains(s.vkey) &&
          s.date <= anchorDate) {
        activeDates.add(s.date);
      }
    }

    // Determine initial state
    int talents;
    int counter;
    LocalDate walkStart;

    // Transition guard: only seed from existing talents anchor if it's at or
    // before the new anchor date. Otherwise fall through to days-anchor
    // derivation. This handles the first merge after code change where the
    // old talents anchor is at nineDaysAgo > pruneDate.
    if (existingTalentsChange >= 0 &&
        existingTalentsDate != null &&
        existingTalentsDate <= anchorDate) {
      final decoded = ScoreUtil.decodeTalents(existingTalentsChange);
      talents = decoded.talents;
      counter = decoded.counter;
      walkStart = existingTalentsDate + 1;
    } else if (daysAnchor != null) {
      // Migration or transition: derive from 'days'
      talents = min(daysChange ~/ ScoreUtil.talentDivisor, ScoreUtil.talentCap);
      counter = 0;
      walkStart = daysAnchor + 1;
    } else {
      // No prior merged data — walk all merged scores
      talents = 0;
      counter = 0;
      LocalDate? earliest;
      for (final d in activeDates) {
        if (earliest == null || d < earliest) earliest = d;
      }
      walkStart = earliest ?? anchorDate;
    }

    // Walk forward through merged region
    for (LocalDate d = walkStart; d <= anchorDate; d = d + 1) {
      if (activeDates.contains(d)) {
        counter++;
        if (counter == ScoreUtil.talentDivisor) {
          talents = min(talents + 1, ScoreUtil.talentCap);
          counter = 0;
        }
      } else {
        if (talents > 0) {
          talents--;
          counter = 0;
        } else {
          counter = 0;
        }
      }
    }

    return (talents: talents, counter: counter);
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
