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
import 'score_info_footer.dart';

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
              .mapVersesToBoxKnown(state.verses, VerseOrder.ALPHABET);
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

          return Card(
            margin: const EdgeInsets.all(16),
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: _buildScoreContent(ctx, filteredScores, filteredLevels, totalScore),
          );
        } else {
          return const SizedBox.shrink();
        }
      },
    );
  }

  Widget _buildScoreContent(BuildContext context, List<int> scores, List<int> levels, int totalScore) {
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
    final theme = Theme.of(context);

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16, isLandscape ? 8 : 12, 16, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with score display
              _buildHeader(context, totalScore),

              // Use a more compact divider
              Divider(height: 8),

              Text(
                L10n.of(context).t8('Scores.total.subtitle'),
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),

        // Chart section - no need for subtitle here anymore
        Expanded(
          child: scores.isEmpty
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
              : Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                  child: _buildChart(context, scores, levels),
                ),
        ),

        // Keep footer as is but update to use default constructor
        const ScoreInfoFooter(),
      ],
    );
  }

  Widget _buildHeader(BuildContext context, int totalScore) {
    return Row(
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
    );
  }

  Widget _buildChart(BuildContext context, List<int> scores, List<int> levels) {
    // Define constants for bar formatting
    const animationDuration = Duration(milliseconds: 500);
    const showValues = true;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
        final screenHeight = MediaQuery.of(context).size.height;
        final isSmallScreen = screenHeight < 640; // Threshold for "small" screens

        // Use 2 columns only on small screens in landscape mode
        final crossAxisCount = (isLandscape && isSmallScreen) ? 2 : 1;

        // Calculate appropriate bar width based on available height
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
    final formatValue = (double value) => value.toInt().toString();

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
                color: item.color.withValues(alpha: 0.2),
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

/// A horizontal bar chart for displaying score data
class HorizontalBarChart extends StatelessWidget {
  final List<ScoreBarData> data;
  final double barHeight;
  final bool showValues;
  final String Function(double)? formatValue;
  final Duration animationDuration;

  const HorizontalBarChart({
    super.key,
    required this.data,
    this.barHeight = 30,
    this.showValues = true,
    this.formatValue,
    this.animationDuration = const Duration(milliseconds: 500),
  });

  @override
  Widget build(BuildContext context) {
    // Sort data by level in descending order (greatest to lowest)
    final sortedData = List<ScoreBarData>.from(data)
      ..sort((a, b) => _extractLevelNumber(b.label).compareTo(_extractLevelNumber(a.label)));

    // Calculate the maximum value for scaling
    final maxValue = sortedData.isNotEmpty
        ? sortedData.map((item) => item.value).reduce((a, b) => math.max(a, b))
        : 0.0;

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: sortedData.length,
      // Reduce the spacing between bars
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final item = sortedData[index];
        return _buildBarItem(context, item, maxValue);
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

  Widget _buildBarItem(BuildContext context, ScoreBarData item, double maxValue) {
    final percentage = maxValue > 0 ? item.value / maxValue : 0.0;
    final textColor = Theme.of(context).colorScheme.onSurface;
    final valueFormatter = formatValue ?? ((value) => value.toString());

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
                color: item.color.withValues(alpha: 0.2),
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
                    valueFormatter(item.value),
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
