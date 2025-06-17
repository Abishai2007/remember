import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:app_core/app_core.dart';
import 'package:repository/repository.dart';

import '../../blocs/blocs.dart';
import '../widgets.dart';
import 'animated_score_display.dart';
import 'score_info_footer.dart';

class HighScores extends StatelessWidget {
  const HighScores({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ScoresBloc, EntitiesState<ScoreEntity>>(
      builder: (context, state) {
        if (state is EntitiesLoadInProgress<ScoreEntity>) {
          return const LoadingIndicator();
        } else if (state is EntitiesLoadSuccess<ScoreEntity>) {
          // Get high scores as DayScore objects
          final highScores = ScoreUtil.highScores(state.items);
          return SingleChildScrollView(
            child: Card(
              margin: const EdgeInsets.all(16),
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: _buildHighScoresList(context, highScores),
            ),
          );
        } else {
          return const SizedBox.shrink();
        }
      },
    );
  }

  Widget _buildHighScoresList(BuildContext context, List<DayScore> highScores) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          itemCount: highScores.length,
          itemBuilder: (ctx, i) => _buildScoreItem(ctx, highScores[i], i),
          separatorBuilder: (ctx, i) => const Divider(thickness: 1),
        ),

        // Account info footer (dates are already shown in high scores)
        const ScoreInfoFooter(showDate: false),

        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildScoreItem(BuildContext context, DayScore score, int index) {
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          // Rank number with circle background
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Theme.of(context).colorScheme.primary.withOpacity(0.9),
              boxShadow: [
                BoxShadow(
                  color: Theme.of(context).shadowColor.withOpacity(0.1),
                  blurRadius: 2,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Center(
              child: Text(
                (index + 1).toString(),
                style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          const SizedBox(width: 16),
          // Score with animation
          Container(
            alignment: Alignment.centerRight,
            width: isLandscape ? 120 : 100,
            child: AnimatedScoreDisplay(
              score: score.change,
              icon: Icons.stars_rounded,
              color: Theme.of(context).colorScheme.secondary,
              textStyle: Theme.of(context).textTheme.headlineSmall!.copyWith(
                fontWeight: FontWeight.w700,
              ),
              isTopScore: index == 0,
              spacing: 4,
            ),
          ),
          const SizedBox(width: 16),
          // Date with weekday on one line and the rest on another
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  score.date.formatDayOfWeek(L10n.of(context).locale),
                  style: Theme.of(context).textTheme.bodyMedium,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                Text(
                  score.date.formatDate(L10n.of(context).locale),
                  style: Theme.of(context).textTheme.bodySmall!.copyWith(
                    color: Theme.of(context).textTheme.bodySmall!.color!.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
