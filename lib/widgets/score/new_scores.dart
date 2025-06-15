import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/services/score_service.dart';
import 'package:repository/repository.dart';

import '../../blocs/blocs.dart';
import '../widgets.dart';

class NewScores extends StatelessWidget {
  const NewScores({super.key});

  @override
  Widget build(BuildContext ctx) {
    return BlocBuilder<ScoresBloc, EntitiesState<ScoreEntity>>(
      builder: (ctx, state) {
        if (state is EntitiesLoadInProgress<ScoreEntity>) {
          return const LoadingIndicator();
        } else if (state is EntitiesLoadSuccess<ScoreEntity>) {
          final dayScores = ScoreService()
              .rangeDays(ScoreUtil.scoreDays(state.items), 7)
              .values
              .toList();
          final weekScore = ScoreService()
              .totalScore(dayScores.map((score) => score.change).toList());
          return Column(
            children: [
              const SizedBox(height: 8),
              Text(
                weekScore.toString(),
                style: Theme.of(ctx).textTheme.headlineMedium!.copyWith(
                    fontWeight: FontWeight.w700,
                    color: Theme.of(ctx).colorScheme.secondary),
              ),
              Text(
                L10n.of(ctx).t8('Scores.newest.summary'),
                style: Theme.of(ctx).textTheme.bodyMedium,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(4, 4, 4, 32),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      // Calculate dynamic bar width based on available width
                      // Minimum width is 20, max is 60
                      final dataCount = dayScores.length;
                      final availableWidth = constraints.maxWidth;
                      // Allocate about 70% of available width for actual bars
                      final totalBarAreaWidth = availableWidth * 0.7;
                      // Calculate width per bar, with some spacing in mind
                      double barWidth = math.min(60, math.max(20, totalBarAreaWidth / dataCount - 10));

                      return ScoreChart.fromScores<DayScore>(
                        data: dayScores,
                        domainFn: (score, _) => score.date == DateService().today
                            ? L10n.of(ctx).t8('Days.today')
                            : score.date.formatDayOfWeek(L10n.of(ctx).locale),
                        measureFn: (score, _) => score.change,
                        colorFn: (score, _) => score.change >= I<CurrentAccount>().dailyGoal
                            ? Theme.of(ctx).colorScheme.secondary
                            : Theme.of(ctx).colorScheme.tertiary,
                        shouldShowLabel: (score, _) => score.change > 0,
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
        } else {
          return const SizedBox.shrink();
        }
      },
    );
  }
}
