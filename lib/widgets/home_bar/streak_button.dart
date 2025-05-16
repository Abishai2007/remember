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
    final effectiveIconColor = Theme.of(ctx).colorScheme.secondary;
    final effectiveTextColor = Theme.of(ctx).colorScheme.secondary;

    return BlocBuilder<ScoresBloc, EntitiesState<ScoreEntity>>(
      builder: (context, state) {
        final streak = state is EntitiesLoadSuccess<ScoreEntity>
            ? I<ScoreService>().getStreak(state.items)
            : 0;
        return streak > 0
            ? Tooltip(
                message: L10n.of(context).t8('Streak.daysLast.summary', ['$streak']),
                child: InkWell(
                    onTap: onStreak != null ? () => onStreak!() : null,
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 4.0, vertical: 4.0),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(
                            Icons.local_fire_department_rounded,
                            color: effectiveIconColor,
                          ),
                          const SizedBox(width: 4),
                          Text('$streak',
                              style: TextStyle(
                                color: effectiveTextColor,
                                fontWeight: FontWeight.bold,
                              )),
                        ]))),
              )
            : const SizedBox.shrink();
      },
    );
  }
}
