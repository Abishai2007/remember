import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:math' as math;
import 'package:app_core/app_core.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/widget_keys.dart';
import 'package:remem_me/widgets/widgets.dart';
import 'package:repository/repository.dart';

import '../../services/score_service.dart';
import '../../util/verse_util.dart';
import 'animated_score_display.dart';
import 'base_score_card.dart';

class TotalScores extends StatelessWidget {
  const TotalScores({super.key});

  @override
  Widget build(BuildContext ctx) {
    return BlocBuilder<TaggedVersesBloc, TaggedVersesState>(
      builder: (ctx, state) {
        if (state is TaggedVersesInProgress) {
          return const LoadingIndicator(
            key: RememMeKeys.scoresLoadInProgressIndicator,
          );
        } else if (state is TaggedVersesSuccess) {
          final knownVerses = VerseUtil
              .mapVersesToBoxKnown((verses: state.verses, order: VerseOrder.ALPHABET_ASC, today: DateService().today));
          final levelScores = ScoreService().scoreLevels(knownVerses);
          final totalScore = ScoreService().totalScore(levelScores);

          // Filter out zero scores to avoid empty segments
          final filteredScores = <int>[];
          final filteredLevels = <int>[];
          for (int i = 0; i < levelScores.length; i++) {
            if (levelScores[i] > 0) {
              filteredScores.add(levelScores[i]);
              filteredLevels.add(i + 1); // Level is 1-based
            }
          }

          return BaseScoreCard(
            subtitle: L10n.of(ctx).t8('Scores.total.subtitle'),
            headerWidget: _buildHeader(ctx, totalScore),
            showDividerInSingleColumn: false, // No divider below subtitle
            contentBuilder: filteredScores.isEmpty
                ? null // Use default empty state
                : Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                    child: _buildChart(ctx, filteredScores, filteredLevels),
                  ),
          );
        } else {
          return const SizedBox.shrink();
        }
      },
    );
  }

  Widget _buildHeader(BuildContext context, int totalScore) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            // Score display with animation
            AnimatedScoreDisplay(
              score: totalScore,
              icon: Icons.stars_rounded,
              color: Theme.of(context).colorScheme.secondary,
              textStyle: Theme.of(context).textTheme.headlineMedium!.copyWith(
                fontWeight: FontWeight.w700,
              ),
              spacing: 8,
            ),

            const SizedBox(width: 12),

            // Summary text
            Expanded(
              child: Text(
                L10n.of(context).t8('Scores.total.summary'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),

        // Use a more compact divider
        const Divider(height: 8),
      ],
    );
  }

  Widget _buildChart(BuildContext context, List<int> scores, List<int> levels) {
    // Define constants for bar formatting
    const animationDuration = Duration(milliseconds: 500);
    const showValues = true;

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = BaseScoreCard.calculateCrossAxisCount(context);

        // Calculate appropriate bar height based on available height
        final dataCount = scores.length;
        final availableHeight = constraints.maxHeight;
        final barHeight = math.min(40.0, math.max(20.0, availableHeight / (dataCount + (crossAxisCount == 1 ? 1 : 0.5)) - 8)).toDouble();

        // Sort data by level in descending order (greatest to lowest)
        final sortedData = List<ScoreBarData>.from(
          List.generate(scores.length, (index) =>
            ScoreBarData(
              value: scores[index].toDouble(),
              label: '${levels[index]}', // Only show the level number
              color: VerseUtil.color(levels[index]),
            )
          )
        )..sort((a, b) => _extractLevelNumber(b.label).compareTo(_extractLevelNumber(a.label)));

        // Calculate the maximum value for scaling
        final maxValue = sortedData.isNotEmpty
            ? sortedData.map((item) => item.value).reduce((a, b) => math.max(a, b))
            : 0.0;

        return GridView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: sortedData.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisExtent: barHeight + 8, // Height of each item plus spacing
            mainAxisSpacing: 0, // Spacing between rows
            crossAxisSpacing: 16, // Spacing between columns when in 2-column mode
          ),
          itemBuilder: (context, index) {
            return _buildBarItem(context, sortedData[index], maxValue, barHeight, showValues, animationDuration);
          },
        );
      },
    );
  }

  // Helper method to extract level number from label
  int _extractLevelNumber(String label) {
    // Extract numeric part from the label (e.g., "Level 3" -> 3)
    final regex = RegExp(r'\d+');
    final match = regex.firstMatch(label);
    return match != null ? int.parse(match.group(0)!) : 0;
  }

  Widget _buildBarItem(BuildContext context, ScoreBarData item, double maxValue, double barHeight, bool showValues, Duration animationDuration) {
    final percentage = maxValue > 0 ? item.value / maxValue : 0.0;
    final textColor = Theme.of(context).colorScheme.onSurface;
    // Define a default value formatter function
    String formatValue(double value) => value.toInt().toString();

    // Extract level number for styling
    final levelNumber = _extractLevelNumber(item.label);

    // Calculate box size based on the barHeight
    final boxSize = math.max(barHeight * 0.9, 20.0);
    final fontSize = math.max(boxSize * 0.4, 10.0);

    return Row(
      children: [
        // Styled bar label - similar to "Verses by Level" in MemoryRetentionMap
        SizedBox(
          width: boxSize + 8, // Dynamic width based on barHeight
          child: Center(
            child: Container(
              width: boxSize,
              height: boxSize,
              decoration: BoxDecoration(
                color: item.color.withAlpha((0.2 * 255).round()),
                borderRadius: BorderRadius.circular(boxSize * 0.15),
                border: Border.all(color: item.color, width: 1),
              ),
              child: Center(
                child: Text(
                  levelNumber.toString(), // Just show the number
                  style: TextStyle(
                    fontSize: fontSize,
                    fontWeight: FontWeight.bold,
                    color: item.color,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
        ),

        const SizedBox(width: 12),

        // Bar and value
        Expanded(
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              // Background bar
              Container(
                height: barHeight,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),

              // Animated value bar
              AnimatedContainer(
                duration: animationDuration,
                curve: Curves.easeOutCubic,
                height: barHeight,
                width: percentage * (MediaQuery.of(context).size.width - 160),
                decoration: BoxDecoration(
                  color: item.color,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),

              // Value label
              if (showValues)
                Positioned(
                  right: 8,
                  child: Text(
                    formatValue(item.value),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                      shadows: [
                        Shadow(
                          color: Colors.white,
                          blurRadius: 2,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Data model for a single score bar
class ScoreBarData {
  final double value;
  final String label;
  final Color color;

  const ScoreBarData({
    required this.value,
    required this.label,
    required this.color,
  });
}
