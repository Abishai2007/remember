import 'package:app_core/app_core.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'dart:math' as math;

// Constants for chart styling
const double kDefaultPadding = 16.0;
const double kChartTooltipPadding = 8.0;
const double kChartTooltipMargin = 8.0;
const double kLabelPadding = 32.0;
const double kLabelWidth = 120.0;
const double kTitleReservedSize = 40.0;
const double kRotatedLabelReservedSize = 40.0;
const double kFontSize = 12.0;
const double kTopPadding = 10.0; // For the 10% padding to maxY
const List<int> kDashArray = [5, 5];

/// A customizable bar chart for displaying score data
class ScoreChart extends StatelessWidget {
  /// The bar groups to display in the chart
  final List<BarChartGroupData> barGroups;

  /// The titles for the bottom axis of the chart
  final List<String> titles;

  /// The rotation angle for the bottom axis labels in degrees
  final int labelRotation;

  /// The goal value to display as a horizontal line (0 to hide)
  final int goal;

  /// The duration for the chart's animation
  final Duration animationDuration;

  /// Whether to show the left axis titles
  final bool showLeftAxisTitles;

  /// Whether to show the grid lines
  final bool showGridLines;

  /// The spacing between bars as a ratio of bar width (0.0 to 1.0)
  final double barSpacing;

  /// The width of each bar in pixels
  final double barWidth;

  /// Creates a score chart with the given parameters
  const ScoreChart({
    super.key,
    required this.barGroups,
    required this.titles,
    this.labelRotation = 0,
    this.goal = 0,
    this.animationDuration = const Duration(milliseconds: 300),
    this.showLeftAxisTitles = true,
    this.showGridLines = true,
    this.barSpacing = 0.2,
    this.barWidth = 22,
  }) : assert(barGroups.length == titles.length,
            'barGroups.length must equal titles.length to prevent index out-of-bounds errors');

  /// Creates a score chart from a list of scores
  ///
  /// [data] - The list of score data
  /// [domainFn] - Function that returns the domain (x-axis) label for a score
  /// [measureFn] - Function that returns the measure (y-axis) value for a score
  /// [colorFn] - Function that returns the color for a score bar
  /// [shouldShowLabel] - Function that determines if a label should be shown for a score
  /// [labelRotation] - The rotation angle for the bottom axis labels in degrees
  /// [goal] - The goal value to display as a horizontal line
  /// [barWidth] - The width of each bar in pixels
  static ScoreChart fromScores<T>({
    required List<T> data,
    required String Function(T, int?) domainFn,
    required int Function(T, int?) measureFn,
    required Color Function(T, int?) colorFn,
    required bool Function(T, int?) shouldShowLabel,
    int labelRotation = 0,
    int goal = 0,
    double barWidth = 22,
    Duration animationDuration = const Duration(milliseconds: 300),
    bool showLeftAxisTitles = true,
    bool showGridLines = true,
    double barSpacing = 0.2,
  }) {
    // Generate titles for the bottom axis
    final titles = data
        .asMap()
        .entries
        .map(
          (entry) => domainFn(entry.value, entry.key),
        )
        .toList();

    // Generate bar groups from the data
    final barGroups = data.asMap().entries.map((entry) {
      final index = entry.key;
      final item = entry.value;
      final value = measureFn(item, index);

      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: value.toDouble(),
            color: colorFn(item, index),
            width: barWidth,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(4),
              topRight: Radius.circular(4),
            ),
            backDrawRodData: BackgroundBarChartRodData(
              show: shouldShowLabel(item, index),
              toY: value.toDouble(),
              color: Colors.transparent,
            ),
          ),
        ],
        showingTooltipIndicators: shouldShowLabel(item, index) ? [0] : [],
      );
    }).toList();

    return ScoreChart(
      barGroups: barGroups,
      titles: titles,
      labelRotation: labelRotation,
      goal: goal,
      animationDuration: animationDuration,
      showLeftAxisTitles: showLeftAxisTitles,
      showGridLines: showGridLines,
      barSpacing: barSpacing,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;
    final goalColor = Theme.of(context).colorScheme.secondaryContainer;
    final effectiveMaxY = _calculateMaxY();

    // Increase right padding to accommodate the last label
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        kDefaultPadding,
        kDefaultPadding,
        kDefaultPadding + 32.0, // Additional 24px padding on the right
        kDefaultPadding
      ),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround, // Changed from center to spaceAround to reduce edge spacing
          minY: 0, // Explicitly set minY to ensure consistent spacing
          maxY: effectiveMaxY,
          barTouchData: BarTouchData(
            enabled: true,
            touchTooltipData: _buildTooltipData(context),
          ),
          titlesData: _buildTitlesData(context, textColor),
          borderData: _buildBorderData(textColor),
          gridData: _buildGridData(textColor),
          extraLinesData: _buildGoalLine(context, goalColor),
          barGroups: barGroups,
          groupsSpace: barWidth * barSpacing,
        ),
        swapAnimationDuration: animationDuration,
      ),
    );
  }

  /// Calculates the maximum Y value for the chart based on the bar values and goal
  double _calculateMaxY() {
    if (barGroups.isEmpty) return 10.0; // Default value if no bars

    final maxBarValue = barGroups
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
            : 10.0; // Ensure we have a reasonable default

    // Add a small padding (10%) to ensure bars don't touch the top
    return calculatedMaxY * 1.1;
  }

  /// Builds a bottom title widget for the given value
  Widget _buildBottomTitle(
      double value, TitleMeta meta, BuildContext context, Color textColor) {
    final index = value.toInt();
    if (index < 0 || index >= titles.length) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 0, left: 80),
      child: Transform.rotate(
        angle: labelRotation * math.pi / 180,
        alignment: Alignment.bottomLeft,
        child: SizedBox(
          width: kLabelWidth,
          child: Text(
            titles[index],
            style: TextStyle(
              color: textColor.withValues(alpha: 0.64),
              fontSize: kFontSize,
            ),
            textAlign: TextAlign.start,
            maxLines: 1,
            overflow: TextOverflow.visible,
          ),
        ),
      ),
    );
  }

  /// Creates tooltip configuration for the chart
  BarTouchTooltipData _buildTooltipData(BuildContext context) {
    return BarTouchTooltipData(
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
    );
  }

  /// Creates title configuration for the chart
  FlTitlesData _buildTitlesData(BuildContext context, Color textColor) {
    return FlTitlesData(
      show: true,
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: labelRotation > 0
              ? kRotatedLabelReservedSize
              : kTitleReservedSize,
          interval: 1,
          getTitlesWidget: (value, meta) =>
              _buildBottomTitle(value, meta, context, textColor),
        ),
      ),
      leftTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: showLeftAxisTitles,
          reservedSize: 40,
          maxIncluded: false,
          minIncluded: false,
          getTitlesWidget: (value, meta) {
            if (value == 0) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(
                value.toInt().toString(),
                style: TextStyle(
                  color: textColor.withValues(alpha: 0.64),
                  fontSize: kFontSize,
                ),
                textAlign: TextAlign.right,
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
    );
  }

  /// Creates border configuration for the chart
  FlBorderData _buildBorderData(Color textColor) {
    return FlBorderData(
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
    );
  }

  /// Creates grid configuration for the chart
  FlGridData _buildGridData(Color textColor) {
    return FlGridData(
      show: showGridLines,
      drawVerticalLine: false,
      getDrawingHorizontalLine: (value) {
        return FlLine(
          color: textColor.withValues(alpha: 0.12),
          strokeWidth: 1,
          dashArray: kDashArray,
        );
      },
    );
  }

  /// Creates goal line configuration for the chart
  ExtraLinesData? _buildGoalLine(BuildContext context, Color goalColor) {
    if (goal <= 0) return null;

    return ExtraLinesData(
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
        )
      ],
    );
  }
}
