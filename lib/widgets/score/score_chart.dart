import 'package:app_core/app_core.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'dart:math' as math;

// Constants for chart styling
const double kDefaultPadding = 16.0;
const double kChartTooltipPadding = 8.0;
const double kChartTooltipMargin = 8.0;
const double kLabelPadding = 12.0;
const double kLabelWidth = 80.0;
const double kTitleReservedSize = 40.0;
const double kRotatedLabelReservedSize = 80.0;
const double kFontSize = 12.0;
const double kTopPadding = 10.0; // For the 10% padding to maxY
const List<int> kDashArray = [5, 5];

class ScoreChart extends StatelessWidget {
  final List<BarChartGroupData> barGroups;
  final List<String> titles;
  final int labelRotation;
  final int goal;

  const ScoreChart({
    super.key,
    required this.barGroups,
    required this.titles,
    this.labelRotation = 0,
    this.goal = 0,
  }) : assert(barGroups.length == titles.length,
            'barGroups.length must equal titles.length to prevent index out-of-bounds errors');

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;
    final goalColor = Theme.of(context).colorScheme.secondaryContainer;

    // Find the maximum value of all bars to ensure proper scaling
    final maxBarValue = barGroups.isEmpty
        ? 0.0
        : barGroups
            .map((group) => group.barRods.isEmpty
                ? 0.0
                : group.barRods
                    .map((rod) => rod.toY)
                    .reduce((a, b) => a > b ? a : b))
            .reduce((a, b) => a > b ? a : b);

    // Set the maxY value based on the higher of the goal or the maximum bar value
    final calculatedMaxY = goal > 0
        ? math.max(goal.toDouble(), maxBarValue)
        : maxBarValue > 0
            ? maxBarValue
            : null;

    // Add a small padding (10%) to ensure bars don't touch the top
    final effectiveMaxY =
        calculatedMaxY != null ? (calculatedMaxY * 1.1) : null;

    return Padding(
      padding: const EdgeInsets.all(kDefaultPadding),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.center,
          maxY: effectiveMaxY,
          barTouchData: BarTouchData(
            enabled: true,
            touchTooltipData: BarTouchTooltipData(
              tooltipBorder: BorderSide.none,
              tooltipPadding: const EdgeInsets.all(kChartTooltipPadding),
              tooltipMargin: kChartTooltipMargin,
              getTooltipColor: (_) =>
                  Theme.of(context).colorScheme.surface.withValues(alpha: 0.8),
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                return BarTooltipItem(
                  rod.toY.round().toString(),
                  TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                  ),
                );
              },
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: labelRotation > 0
                    ? kRotatedLabelReservedSize
                    : kTitleReservedSize,
                interval: 1,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 || index >= titles.length) {
                    return const SizedBox.shrink();
                  }

                  return Padding(
                    padding: const EdgeInsets.only(top: kLabelPadding),
                    child: Transform.rotate(
                      angle: labelRotation * math.pi / 180,
                      alignment: Alignment.bottomCenter,
                      child: SizedBox(
                        width: kLabelWidth,
                        // Increase to accommodate longer texts
                        child: Text(
                          titles[index],
                          style: TextStyle(
                            color: textColor.withValues(alpha: 0.64),
                            fontSize: kFontSize,
                          ),
                          textAlign: TextAlign.start,
                          maxLines: 1, // Ensure text doesn't wrap
                          overflow: TextOverflow
                              .visible, // Allow text to overflow its container
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                maxIncluded: false,
                minIncluded: false,
                getTitlesWidget: (value, meta) {
                  if (value == 0) return const SizedBox.shrink();
                  return Text(
                    value.toInt().toString(),
                    style: TextStyle(
                      color: textColor.withValues(alpha: 0.64),
                      fontSize: kFontSize,
                    ),
                  );
                },
              ),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
          ),
          borderData: FlBorderData(
            show: true,
            border: Border(
              bottom: BorderSide(
                color: textColor.withValues(alpha: 0.12),
                width: 1,
              ),
              left: BorderSide(
                color: textColor.withValues(alpha: 0.12),
                width: 1,
              ),
            ),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: textColor.withValues(alpha: 0.12),
                strokeWidth: 1,
                dashArray: kDashArray,
              );
            },
          ),
          extraLinesData: goal > 0
              ? ExtraLinesData(
                  horizontalLines: [
                    HorizontalLine(
                      y: goal.toDouble(),
                      color: goalColor,
                      strokeWidth: 2,
                      dashArray: kDashArray,
                      label: HorizontalLineLabel(
                          show: true,
                          alignment: Alignment.topRight,
                          padding: const EdgeInsets.only(bottom: 5, right: 5),
                          style: TextStyle(
                            color: goalColor,
                            fontWeight: FontWeight.bold,
                          ),
                          labelResolver: (line) =>
                              L10n.of(context).t8('Scores.goal.title')),
                    ),
                  ],
                )
              : null,
          barGroups: barGroups,
        ),
        swapAnimationDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  /// Factory method to create a ScoreChart from data
  static ScoreChart fromScores<T>({
    required List<T> data,
    required String Function(T, int) domainFn,
    required int Function(T, int) measureFn,
    required Color Function(T, int) colorFn,
    required bool Function(T, int) shouldShowLabel,
    int labelRotation = 0,
    int goal = 0,
    Key? key,
    double barWidth = 20,
  }) {
    final barGroups = <BarChartGroupData>[];
    final titles = <String>[];

    for (int i = 0; i < data.length; i++) {
      final item = data[i];
      final value = measureFn(item, i);
      titles.add(domainFn(item, i));

      barGroups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: value.toDouble(),
              color: colorFn(item, i),
              width: barWidth,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(4),
              ),
            ),
          ],
          showingTooltipIndicators: shouldShowLabel(item, i) ? [0] : [],
        ),
      );
    }

    return ScoreChart(
      key: key,
      barGroups: barGroups,
      titles: titles,
      labelRotation: labelRotation,
      goal: goal,
    );
  }
}
