import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:repository/repository.dart';

import '../../blocs/blocs.dart';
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
    }, builder: (context, state) {
      return FutureBuilder<({LocalDate date, int value})?>(
          future: compute(ScoreUtil.getStreak, (
            scores: state is EntitiesLoadSuccess<ScoreEntity>
                ? state.items
                : <ScoreEntity>[],
            today: I<DateService>().today,
          )),
          builder: (context, snapshot) {
            final streak = snapshot.data;
            return _buildStreakContent(context, streak);
          });
    });
  }

  Widget _buildStreakContent(
      BuildContext ctx, ({LocalDate date, int value})? streak) {
    final today = I<DateService>().today;
    final hasStreak = streak != null && streak.value > 0;
    final isStale = hasStreak && streak.date < today;

    final color = _getStreakColor(ctx, hasStreak, isStale);
    final tooltipMessage = _getStreakTooltip(ctx, streak, hasStreak, isStale);

    return Tooltip(
        message: tooltipMessage,
        child: InkWell(
            onTap: () => I<NavigationCubit>()
                .go(ScoresPath(initialViewType: ScoreViewType.calendar)),
            borderRadius: BorderRadius.circular(24),
            child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(
                    Icons.local_fire_department_rounded,
                    color: color,
                  ),
                  if (hasStreak) ...[
                    const SizedBox(width: 4),
                    Text('${streak.value}',
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.bold,
                        )),
                  ],
                ]))));
  }

  Color _getStreakColor(BuildContext ctx, bool hasStreak, bool isStale) {
    if (!hasStreak) {
      return Theme.of(ctx).disabledColor;
    } else if (isStale) {
      return Theme.of(ctx).colorScheme.tertiary; // Stale color
    } else {
      return Theme.of(ctx).colorScheme.secondary; // Active color
    }
  }

  String _getStreakTooltip(BuildContext ctx,
      ({LocalDate date, int value})? streak, bool hasStreak, bool isStale) {
    if (!hasStreak) {
      return L10n.of(ctx).t8('Streak.day.none');
    } else {
      final streakMessage = L10n.of(ctx).t8(
          streak!.value == 1 ? 'Streak.day.first' : 'Streak.day.continued',
          ['${streak.value}']);
      final stateMessage = L10n.of(ctx)
          .t8(isStale ? 'Streak.state.stale' : 'Streak.state.active');
      return L10n.of(ctx).joinSentences(streakMessage, stateMessage);
    }
  }
}
