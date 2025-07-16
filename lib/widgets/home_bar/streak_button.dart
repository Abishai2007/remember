import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:repository/repository.dart';

import '../../blocs/blocs.dart';

class StreakButton extends StatelessWidget {
  final Function? onTap;

  const StreakButton({
    super.key,
    this.onTap,
  });

  @override
  Widget build(BuildContext ctx) {
    return BlocBuilder<ScoresBloc, EntitiesState<ScoreEntity>>(
      buildWhen: (prev, next) {
        return next is EntitiesLoadSuccess<ScoreEntity> &&
            next.items.isNotEmpty &&
            (prev is! EntitiesLoadSuccess<ScoreEntity> ||
                prev.items.isEmpty ||
                next.items.last.date != prev.items.last.date);
      },
      builder: (context, state) {
        final streak = ScoreUtil.getStreak((
          scores: state is EntitiesLoadSuccess<ScoreEntity>
              ? state.items
              : <ScoreEntity>[],
          today: I<DateService>().today
        ));
        return streak != null && streak.value > 1
            ? _button(context, streak)
            : const SizedBox.shrink();
      },
    );
  }

  Tooltip _button(BuildContext ctx, ({LocalDate date, int value}) streak) {
    final today = I<DateService>().today;
    final isStale = streak.date < today;
    final color = isStale
        ? Theme.of(ctx).disabledColor // stale color
        : Theme.of(ctx).colorScheme.secondary; // active color
    return Tooltip(
      message: L10n.of(ctx).joinSentences(
        L10n.of(ctx).t8(streak.value == 1 ? 'Streak.day.first' : 'Streak.day.continued', ['${streak.value}']),
        L10n.of(ctx).t8('Streak.${isStale ? 'stale' : 'active'}'),
      ),
      child: InkWell(
          onTap: onTap != null ? () => onTap!() : null,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 4.0, vertical: 4.0),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(
                  Icons.local_fire_department_rounded,
                  color: color,
                ),
                const SizedBox(width: 4),
                Text('${streak.value}',
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                    )),
              ]))),
    );
  }
}
