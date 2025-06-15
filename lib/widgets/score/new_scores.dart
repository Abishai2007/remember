import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/services/score_service.dart';
import 'package:repository/repository.dart';

import '../../blocs/blocs.dart';
import '../widgets.dart';

enum ScoreViewType {
  day,
  week
}

class NewScores extends StatefulWidget {
  const NewScores({super.key});

  @override
  State<NewScores> createState() => _NewScoresState();
}

class _NewScoresState extends State<NewScores> {
  ScoreViewType _viewType = ScoreViewType.day;

  void _toggleViewType() {
    setState(() {
      _viewType = _viewType == ScoreViewType.day
          ? ScoreViewType.week
          : ScoreViewType.day;
    });
  }

  @override
  Widget build(BuildContext ctx) {
    return BlocBuilder<ScoresBloc, EntitiesState<ScoreEntity>>(
      builder: (ctx, state) {
        if (state is EntitiesLoadInProgress<ScoreEntity>) {
          return const LoadingIndicator();
        } else if (state is EntitiesLoadSuccess<ScoreEntity>) {
          if (_viewType == ScoreViewType.day) {
            return _buildDayView(ctx, state);
          } else {
            return _buildWeekView(ctx, state);
          }
        } else {
          return const SizedBox.shrink();
        }
      },
    );
  }

  Widget _buildDayView(BuildContext ctx, EntitiesLoadSuccess<ScoreEntity> state) {
    final dayScores = ScoreService()
        .rangeDays(ScoreUtil.scoreDays(state.items), 7)
        .values
        .toList();
    final weekScore = ScoreService()
        .totalScore(dayScores.map((score) => score.change).toList());

    return _buildScoreView(
      ctx,
      dayScores,
      weekScore,
      L10n.of(ctx).t8('Scores.newest.summary'),
      (score, _) => score.date == DateService().today
          ? L10n.of(ctx).t8('Days.today')
          : score.date.formatDayOfWeek(L10n.of(ctx).locale),
    );
  }

  Widget _buildWeekView(BuildContext ctx, EntitiesLoadSuccess<ScoreEntity> state) {
    final weekScores = ScoreService()
        .rangeWeeks(ScoreUtil.scoreWeeks(state.items), 7)
        .values
        .toList();
    final totalScore = ScoreService()
        .totalScore(weekScores.map((score) => score.change).toList());

    return _buildScoreView(
      ctx,
      weekScores,
      totalScore,
      L10n.of(ctx).t8('Scores.newest.weekly'),
      (score, _) => score.startDate == DateService().today.startOfWeek()
          ? L10n.of(ctx).t8('Weeks.thisWeek')
          : score.startDate.formatShortDate(L10n.of(ctx).locale),
    );
  }

  Widget _buildScoreView<T>(
    BuildContext ctx,
    List<T> data,
    int totalScore,
    String summaryText,
    String Function(T, int?) domainFn,
  ) {
    return Column(
      children: [
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              totalScore.toString(),
              style: Theme.of(ctx).textTheme.headlineMedium!.copyWith(
                  fontWeight: FontWeight.w700,
                  color: Theme.of(ctx).colorScheme.secondary),
            ),
            const SizedBox(width: 10),
            IconButton(
              icon: Icon(
                _viewType == ScoreViewType.day
                    ? Icons.calendar_view_day
                    : Icons.calendar_view_week,
                size: 20,
                color: Theme.of(ctx).colorScheme.secondary,
              ),
              onPressed: _toggleViewType,
              tooltip: _viewType == ScoreViewType.day
                  ? L10n.of(ctx).t8('Scores.view.week')
                  : L10n.of(ctx).t8('Scores.view.day'),
            ),
          ],
        ),
        Text(
          summaryText,
          style: Theme.of(ctx).textTheme.bodyMedium,
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 32),
            child: LayoutBuilder(
              builder: (context, constraints) {
                // Calculate dynamic bar width based on available width
                // Minimum width is 20, max is 60
                final dataCount = data.length;
                final availableWidth = constraints.maxWidth;
                // Allocate about 70% of available width for actual bars
                final totalBarAreaWidth = availableWidth * 0.7;
                // Calculate width per bar, with some spacing in mind
                double barWidth = math.min(60, math.max(20, totalBarAreaWidth / dataCount - 10));

                return ScoreChart.fromScores<T>(
                  data: data,
                  domainFn: domainFn,
                  measureFn: (score, _) {
                    if (score is DayScore) return score.change;
                    if (score is WeekScore) return score.change;
                    return 0;
                  },
                  colorFn: (score, _) {
                    final value = score is DayScore ? score.change : (score is WeekScore ? score.change : 0);
                    return value >= I<CurrentAccount>().dailyGoal
                        ? Theme.of(ctx).colorScheme.secondary
                        : Theme.of(ctx).colorScheme.tertiary;
                  },
                  shouldShowLabel: (score, _) {
                    final value = score is DayScore ? score.change : (score is WeekScore ? score.change : 0);
                    return value > 0;
                  },
                  labelRotation: 30,
                  goal: I<CurrentAccount>().dailyGoal,
                  barWidth: barWidth,
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
