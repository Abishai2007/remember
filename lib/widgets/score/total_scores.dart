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

          return SingleChildScrollView(
            child: Card(
              margin: const EdgeInsets.all(16),
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: _buildScoreContent(ctx, filteredScores, filteredLevels, totalScore),
            ),
          );
        } else {
          return const SizedBox.shrink();
        }
      },
    );
  }

  Widget _buildScoreContent(BuildContext context, List<int> scores, List<int> levels, int totalScore) {
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16, isLandscape ? 8 : 16, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with score display
              _buildHeader(context, totalScore),

              const Divider(height: 24),
            ],
          ),
        ),

        // Chart section
        scores.isEmpty
            ? Padding(
                padding: const EdgeInsets.all(24.0),
                child: Center(
                  child: Text(
                    L10n.of(context).t8('Scores.no_data'),
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              )
            : Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                child: _buildChart(context, scores, levels),
              ),

        // Account and date info footer
        const ScoreInfoFooter(showDate: true),

        const SizedBox(height: 8),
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
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }

  Widget _buildChart(BuildContext context, List<int> scores, List<int> levels) {
    // Calculate appropriate bar height
    final dataCount = scores.length;
    final barHeight = math.min(40.0, math.max(20.0, 200.0 / (dataCount + 1) - 8));

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Add title with Level information
        Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: Text(
            L10n.of(context).t8('Scores.total.subtitle'),
            style: Theme.of(context).textTheme.titleSmall!.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        // Chart - without using Expanded
        HorizontalBarChart(
          data: List.generate(scores.length, (index) =>
            ScoreBarData(
              value: scores[index].toDouble(),
              label: '${levels[index]}', // Only show the level number
              color: VerseUtil.color(levels[index]),
            )
          ),
          barHeight: barHeight,
          showValues: true,
          formatValue: (value) => value.toInt().toString(),
          animationDuration: const Duration(milliseconds: 600),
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

    // Use Column instead of ListView to avoid nested scrolling issues
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 8),
        ...List.generate(sortedData.length, (index) {
          final item = sortedData[index];
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildBarItem(context, item, maxValue),
              if (index < sortedData.length - 1)
                const SizedBox(height: 8),
            ],
          );
        }),
        const SizedBox(height: 8),
      ],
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

    return Row(
      children: [
        // Styled bar label - similar to "Verses by Level" in MemoryRetentionMap
        SizedBox(
          width: 40, // Fixed width for all level labels
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: item.color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: item.color, width: 1),
              ),
              child: Text(
                levelNumber.toString(), // Just show the number
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: item.color,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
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
