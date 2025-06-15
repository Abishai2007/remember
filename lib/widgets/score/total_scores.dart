import 'package:fl_chart/fl_chart.dart';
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
          return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const SizedBox(
              height: 8,
            ),
            Text(
              totalScore.toString(),
              style: Theme.of(ctx).textTheme.headlineMedium!.copyWith(
                  fontWeight: FontWeight.w700,
                  color: Theme.of(ctx).colorScheme.secondary),
            ),
            Text(
              L10n.of(ctx).t8('Scores.total.summary'),
              style: Theme.of(ctx).textTheme.bodyMedium,
            ),
            Expanded(
                child: Padding(
                    padding: const EdgeInsets.fromLTRB(4, 4, 4, 32),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        // Filter out zero scores to avoid empty segments
                        final filteredScores = <int>[];
                        final filteredLevels = <int>[];
                        for (int i = 0; i < levelScores.length; i++) {
                          if (levelScores[i] > 0) {
                            filteredScores.add(levelScores[i]);
                            filteredLevels.add(i + 1); // Level is 1-based
                          }
                        }

                        return filteredScores.isEmpty
                            ? Center(
                                child: Text(
                                  L10n.of(ctx).t8('Scores.no_data'),
                                  style: Theme.of(ctx).textTheme.bodyLarge,
                                ),
                              )
                            : PieChart(
                                PieChartData(
                                  sectionsSpace: 2,
                                  centerSpaceRadius: 40,
                                  sections: _generatePieChartSections(
                                    filteredScores,
                                    filteredLevels,
                                    context,
                                  ),
                                  pieTouchData: PieTouchData(
                                    touchCallback: (FlTouchEvent event, pieTouchResponse) {
                                      // Add touch interactivity if needed
                                    },
                                  ),
                                ),
                              );
                      },
                    ))),
          ]);
        } else {
          return const SizedBox.shrink();
        }
      },
    );
  }

  List<PieChartSectionData> _generatePieChartSections(
      List<int> scores, List<int> levels, BuildContext context) {
    final total = scores.reduce((a, b) => a + b);
    final radius = math.max(0, math.min(100, (MediaQuery.of(context).size.width - 80) / 2));

    return List.generate(scores.length, (index) {
      final score = scores[index];
      final level = levels[index];
      final percentage = (score / total * 100).toStringAsFixed(1);

      return PieChartSectionData(
        color: VerseUtil.color(level),
        value: score.toDouble(),
        title: '$percentage%',
        titlePositionPercentageOffset: 0.55,
        radius: radius.toDouble(),
        titleStyle: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          shadows: [
            Shadow(
              color: Colors.black,
              blurRadius: 2,
            ),
          ],
        ),
        badgeWidget: _buildLevelBadge(level, context),
        badgePositionPercentageOffset: 1.1,
      );
    });
  }

  Widget _buildLevelBadge(int level, BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: VerseUtil.color(level).withOpacity(0.9),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Text(
        '${L10n.of(context).t8('Verse.level')} $level',
        style: TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
