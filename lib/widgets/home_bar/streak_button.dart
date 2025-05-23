import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/services/score_service.dart';
import 'package:repository/repository.dart';

import '../../blocs/blocs.dart';

class StreakButton extends StatelessWidget {
  final Function? onStreak;

  const StreakButton({
    super.key,
    this.onStreak,
  });

  @override
  Widget build(BuildContext ctx) {
    return BlocBuilder<ScoresBloc, EntitiesState<ScoreEntity>>(
      buildWhen: (prev, next) {
        return next is EntitiesLoadSuccess<ScoreEntity> &&
            next.items.isNotEmpty &&
            (prev is! EntitiesLoadSuccess<ScoreEntity> ||
                prev.items.isEmpty ||
                next.items.last.date > prev.items.last.date);
      },
      builder: (context, state) {
        final streak = I<ScoreService>()
            .getStreak(scores: (state as EntitiesLoadSuccess<ScoreEntity>).items);
        return streak != null
            ? _button(context, streak)
            : const SizedBox.shrink();
      },
    );
  }

  Tooltip _button(BuildContext ctx, ScoreEntity streak) {
    final today = I<DateService>().today;
    final color = streak.date < today
        ? Theme.of(ctx).disabledColor  // stale color
        : Theme.of(ctx).colorScheme.secondary;   // active color
    return Tooltip(
              message:
                  L10n.of(ctx).t8('Streak.daysLast.summary', ['$streak']),
              child: InkWell(
                  onTap: onStreak != null ? () => onStreak!() : null,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 4.0, vertical: 4.0),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(
                          Icons.local_fire_department_rounded,
                          color: color,
                        ),
                        const SizedBox(width: 4),
                        Text('${streak.change}',
                            style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.bold,
                            )),
                      ]))),
            );
  }
}
