import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:material_symbols_icons/symbols.dart';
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
      return FutureBuilder<({LocalDate date, int value, int talents})?>(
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
      BuildContext ctx,
      ({LocalDate date, int value, int talents})? streak) {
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
      color = Theme.of(ctx).brightness == Brightness.dark
          ? FlatDark.grey
          : Flat.grey;
      displayValue = '${streak.talents}';
    } else {
      // Stale, no talents — last chance!
      icon = Icons.local_fire_department_rounded;
      color = Theme.of(ctx).colorScheme.tertiary;
      displayValue = '${streak.value}';
    }

    final tooltipMessage =
        _getStreakTooltip(ctx, streak, hasStreak, isStale, hasTalents);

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

  String _getStreakTooltip(
      BuildContext ctx,
      ({LocalDate date, int value, int talents})? streak,
      bool hasStreak,
      bool isStale,
      bool hasTalents) {
    if (!hasStreak) {
      return L10n.of(ctx).t8('Streak.day.none');
    }
    final streakMessage = L10n.of(ctx).t8(
        streak!.value == 1 ? 'Streak.day.first' : 'Streak.day.continued',
        ['${streak.value}']);
    if (!isStale) {
      final stateMessage = L10n.of(ctx).t8('Streak.state.active');
      return L10n.of(ctx).joinSentences(streakMessage, stateMessage);
    }
    if (hasTalents) {
      final talentMessage = L10n.of(ctx).t8(
          streak.talents == 1 ? 'Talent.one' : 'Talent.count',
          ['${streak.talents}']);
      return L10n.of(ctx).joinSentences(streakMessage, talentMessage);
    }
    final stateMessage = L10n.of(ctx).t8('Talent.warning');
    return L10n.of(ctx).joinSentences(streakMessage, stateMessage);
  }
}
