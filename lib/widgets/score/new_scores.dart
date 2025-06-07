import 'package:app_core/app_core.dart';
import 'package:fl_chart/fl_chart.dart';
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
                  child: ScoreChart.fromScores<DayScore>(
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
