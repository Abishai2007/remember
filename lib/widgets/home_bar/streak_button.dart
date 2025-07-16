import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:repository/repository.dart';

import '../../blocs/blocs.dart';

import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/paths/paths.dart';
import 'package:remem_me/widgets/score/new_scores.dart';

class StreakButton extends StatelessWidget {
  const StreakButton({
    super.key,
  });

  @override
  Widget build(BuildContext ctx) {
    return BlocBuilder<ScoresBloc, EntitiesState<ScoreEntity>>(
      buildWhen: (prev, next) {
        return next is EntitiesLoadSuccess<ScoreEntity>;
      },
      builder: (context, state) {
        final streak = ScoreUtil.getStreak((
          scores: state is EntitiesLoadSuccess<ScoreEntity>
              ? state.items
              : <ScoreEntity>[],
          today: I<DateService>().today
        ));
        return _buildStreakContent(context, streak);
      },
    );
  }

  Widget _buildStreakContent(BuildContext ctx, ({LocalDate date, int value})? streak) {
    final today = I<DateService>().today;
    final hasStreak = streak != null && streak.value > 0;
    final isStale = hasStreak && streak.date < today;

    Color color;
    String tooltipMessage;
    bool showStreakValue = false;

    if (!hasStreak) {
      color = Theme.of(ctx).disabledColor;
      tooltipMessage = L10n.of(ctx).t8('Streak.day.none');
    } else {
      if (isStale) {
        color = Theme.of(ctx).colorScheme.tertiary; // Stale color
        tooltipMessage = L10n.of(ctx).joinSentences(
          L10n.of(ctx).t8(streak!.value == 1 ? 'Streak.day.first' : 'Streak.day.continued', ['${streak.value}']),
          L10n.of(ctx).t8('Streak.state.stale'),
        );
      } else {
        color = Theme.of(ctx).colorScheme.secondary; // Active color
        tooltipMessage = L10n.of(ctx).joinSentences(
          L10n.of(ctx).t8(streak!.value == 1 ? 'Streak.day.first' : 'Streak.day.continued', ['${streak.value}']),
          L10n.of(ctx).t8('Streak.state.active'),
        );
      }
      showStreakValue = true;
    }

    return Tooltip(
      message: tooltipMessage,
      child: InkWell(
        onTap: () => I<NavigationCubit>().go(ScoresPath(initialViewType: ScoreViewType.calendar)),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 4.0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.local_fire_department_rounded,
                color: color,
              ),
              if (showStreakValue) ...[
                const SizedBox(width: 4),
                Text(
                  '${streak!.value}',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
