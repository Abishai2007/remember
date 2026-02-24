import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:remem_me/services/score_service.dart';
import 'package:repository/repository.dart';

import '../../blocs/blocs.dart';
import 'package:remem_me/paths/paths.dart';
import 'package:remem_me/widgets/score/new_scores.dart';

class StreakButton extends StatefulWidget {
  const StreakButton({
    super.key,
  });

  @override
  State<StreakButton> createState() => _StreakButtonState();
}

class _StreakButtonState extends State<StreakButton> {
  Future<StreakResult?>? _streakFuture;
  List<ScoreEntity>? _lastItems;
  LocalDate? _lastToday;

  Future<StreakResult?> _getStreakFuture(
      List<ScoreEntity> items, LocalDate today) {
    if (!identical(items, _lastItems) || today != _lastToday) {
      _lastItems = items;
      _lastToday = today;
      _streakFuture =
          compute(ScoreUtil.getStreak, (scores: items, today: today, pruneDate: null));
    }
    return _streakFuture!;
  }

  @override
  Widget build(BuildContext ctx) {
    return BlocBuilder<ScoresBloc, EntitiesState<ScoreEntity>>(
        buildWhen: (prev, next) {
      return next is EntitiesLoadSuccess<ScoreEntity>;
    }, builder: (context, state) {
      return FutureBuilder<StreakResult?>(
          future: _getStreakFuture(
            state is EntitiesLoadSuccess<ScoreEntity>
                ? state.items
                : <ScoreEntity>[],
            I<DateService>().today,
          ),
          builder: (context, snapshot) {
            final streak = snapshot.data;
            return _buildStreakContent(context, streak);
          });
    });
  }

  Widget _buildStreakContent(BuildContext ctx, StreakResult? streak) {
    final today = I<DateService>().today;
    final hasStreak = streak != null && streak.value > 0;
    final isStale = hasStreak && streak.date < today;
    final hasTalents = hasStreak && streak.talents > 0;

    // Determine icon and display value based on state
    final IconData icon;
    final Color color;
    final String? displayValue;

    if (!hasStreak) {
      icon = Icons.local_fire_department_rounded;
      color = Theme.of(ctx).disabledColor;
      displayValue = null;
    } else if (!isStale) {
      // Active streak — scored today
      icon = Icons.local_fire_department_rounded;
      color = Theme.of(ctx).colorScheme.secondary;
      displayValue = '${streak.value}';
    } else if (hasTalents) {
      // Stale, has talents — show crown + remaining talents
      icon = Symbols.crown_rounded;
      color = streak.talents >= ScoreUtil.talentCap
          ? Theme.of(ctx).colorScheme.secondary
          : Theme.of(ctx).brightness == Brightness.dark
              ? FlatDark.grey
              : Flat.grey;
      displayValue = '${streak.talents}';
    } else {
      // Stale, no talents — last chance!
      icon = Icons.local_fire_department_rounded;
      color = Theme.of(ctx).colorScheme.tertiary;
      displayValue = '${streak.value}';
    }

    return Tooltip(
        message: ScoreService.streakText(ctx, streak,
            hasStreak: hasStreak, isStale: isStale),
        child: InkWell(
            onTap: () => I<NavigationCubit>()
                .go(ScoresPath(initialViewType: ScoreViewType.calendar)),
            borderRadius: BorderRadius.circular(24),
            child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(icon, color: color),
                  if (displayValue != null) ...[
                    const SizedBox(width: 4),
                    Text(displayValue,
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.bold,
                        )),
                  ],
                ]))));
  }

}
