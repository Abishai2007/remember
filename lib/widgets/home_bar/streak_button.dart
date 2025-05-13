import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/services/score_service.dart';
import 'package:repository/repository.dart';

import '../../blocs/blocs.dart';
import '../../theme.dart';

class StreakButton extends StatelessWidget {
  final Function? onStreak;

  const StreakButton({
    super.key,
    this.onStreak,
  });

  @override
  Widget build(BuildContext ctx) {
    final effectiveIconColor = AppTheme.twilight.colorScheme.secondary;
    final effectiveTextColor = AppTheme.twilight.colorScheme.secondary;

    return BlocBuilder<ScoresBloc, EntitiesState<ScoreEntity>>(
      builder: (context, state) {
        if (state is EntitiesLoadSuccess<ScoreEntity>) {
          final streak = I<ScoreService>().getStreak(state.items);

          return InkWell(
              onTap: onStreak != null ? () => onStreak!() : null,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8.0, vertical: 4.0),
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
                  ])));
        }
        return const SizedBox.shrink();
      },
    );
  }
}
