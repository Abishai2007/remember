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
          return Card(
            margin: const EdgeInsets.all(16),
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: _buildHighScoresList(context, highScores),
          );
        } else {
          return const SizedBox.shrink();
        }
      },
    );
  }

  Widget _buildHighScoresList(BuildContext context, List<DayScore> highScores) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenHeight < 640; // Threshold for "small" screens
    final theme = Theme.of(context);

    // Use 2 columns only on small screens in landscape mode
    final crossAxisCount = (isLandscape && isSmallScreen) ? 2 : 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 2),
          child: Text(
            L10n.of(context).t8('Scores.highest.subtitle'),
            style: theme.textTheme.bodySmall,
          ),
        ),
        if (crossAxisCount == 1) ...[
          const SizedBox(height: 6),
          const Divider(thickness: 0.5, height: 0, indent: 16, endIndent: 16)
        ],
        Expanded(
          child: highScores.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.analytics_outlined,
                        size: 48,
                        color: Theme.of(context).colorScheme.outline,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        L10n.of(context).t8('Scores.no_data'),
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                  itemCount: highScores.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    mainAxisExtent: 60, // Adjust this value to match your item height
                    mainAxisSpacing: 0, // Remove spacing to add divider manually
                    crossAxisSpacing:
                        16, // Add spacing between columns when in 2-column mode
                  ),
                  itemBuilder: (ctx, i) {
                    final Widget item = _buildScoreItem(ctx, highScores[i], i);

                    // Always add dividers, regardless of column count
                    // But don't add divider after the last item in each column
                    final bool isLastInColumn =
                        i % crossAxisCount == crossAxisCount - 1;
                    final bool isLastRow = i >= highScores.length - crossAxisCount;

                    // For 1-column layout: add horizontal dividers
                    // For 2-column layout: add vertical dividers
                    if (crossAxisCount == 1) {
                      // Single column - add horizontal dividers except after the last item
                      final bool needsHorizontalDivider = i < highScores.length - 1;
                      return Column(
                        children: [
                          Expanded(child: item),
                          if (needsHorizontalDivider)
                            const Divider(thickness: 0.5, height: 1),
                        ],
                      );
                    } else {
                      // Two columns - add vertical dividers between columns only
                      final bool needsVerticalDivider = !isLastInColumn;
                      return Row(
                        children: [
                          Expanded(child: item),
                          if (needsVerticalDivider)
                            const VerticalDivider(
                              width: 1,
                              thickness: 0.5,
                              color: Colors.grey,
                            ),
                        ],
                      );
                    }
                  },
                ),
        ),

        // Account info footer
        const ScoreInfoFooter(),
      ],
    );
  }

  Widget _buildScoreItem(BuildContext context, DayScore score, int index) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          // Rank number with circle background
          Container(
            width: 30,
            height: 30,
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
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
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
          const SizedBox(width: 12),
          // Date with weekday on one line and the rest on another
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  score.date.formatDayOfWeek(L10n.of(context).locale),
                  style: Theme.of(context).textTheme.bodyMedium,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                const SizedBox(height: 0), // Reduce spacing between text lines
                Text(
                  score.date.formatDate(L10n.of(context).locale),
                  style: Theme.of(context).textTheme.bodySmall!.copyWith(
                        color: Theme.of(context)
                            .textTheme
                            .bodySmall!
                            .color!
                            .withOpacity(0.7),
                        height: 0.9, // Reduce line height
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
