import 'dart:math';

import 'package:app_core/app_core.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

const double _kMinFrequency = 1.25;
const double _kMaxFrequency = 3.0;
const int _kFrequencyDivisions = 35; // step = 0.05
const int _kMinReviewLimit = 7;
const int _kLevelCount = 12;

class ReviewScheduleConfigurator extends StatefulWidget {
  final double initialFrequency;
  final int initialLimit;
  final FormFieldSetter<double> onFrequencySaved;
  final FormFieldSetter<int> onLimitSaved;
  final List<String>? frequencyErrors;
  final List<String>? limitErrors;

  const ReviewScheduleConfigurator({
    super.key,
    required this.initialFrequency,
    required this.initialLimit,
    required this.onFrequencySaved,
    required this.onLimitSaved,
    this.frequencyErrors,
    this.limitErrors,
  });

  @override
  State<ReviewScheduleConfigurator> createState() =>
      _ReviewScheduleConfiguratorState();
}

class _ReviewScheduleConfiguratorState
    extends State<ReviewScheduleConfigurator> {
  late double _frequency;
  late int _limit;
  final _frequencyFieldKey = GlobalKey<FormFieldState<double>>();
  final _limitFieldKey = GlobalKey<FormFieldState<int>>();

  @override
  void initState() {
    super.initState();
    _frequency = widget.initialFrequency.clamp(
        _kMinFrequency, _kMaxFrequency);
    // Snap to nearest 0.05
    _frequency = (_frequency * 20).round() / 20;
    _limit = widget.initialLimit.clamp(0, MAX_REVIEW_LIMIT);
  }

  String _frequencyLabel(BuildContext context) {
    final l10n = L10n.of(context);
    if (_frequency < 1.40) return l10n.t8('Frequency.veryOften');
    if (_frequency < 1.65) return l10n.t8('Frequency.often');
    if (_frequency < 2.25) return l10n.t8('Frequency.normally');
    if (_frequency < 2.75) return l10n.t8('Frequency.rarely');
    return l10n.t8('Frequency.veryRarely');
  }

  /// Convert review limit to a 0-1 slider position.
  /// Left (0.0) = most restrictive (_kMinReviewLimit), right (1.0) = unlimited (0).
  /// Uses sqrt scale for better low-end granularity.
  double _limitToSlider(int limit) {
    if (limit <= 0) return 1.0; // unlimited = far right
    final clamped = limit.clamp(_kMinReviewLimit, MAX_REVIEW_LIMIT);
    final normalized = sqrt(
        (clamped - _kMinReviewLimit) / (MAX_REVIEW_LIMIT - _kMinReviewLimit));
    return normalized * 0.95; // reserve top 5% for "unlimited" snap
  }

  /// Convert 0-1 slider position back to review limit.
  int _sliderToLimit(double value) {
    if (value > 0.95) return 0; // unlimited
    final normalized = value / 0.95;
    final range = MAX_REVIEW_LIMIT - _kMinReviewLimit;
    return (normalized * normalized * range + _kMinReviewLimit)
        .round()
        .clamp(_kMinReviewLimit, MAX_REVIEW_LIMIT);
  }

  List<_LevelInterval> _computeIntervals() {
    return List.generate(_kLevelCount, (i) {
      final level = i + 1;
      final raw = pow(_frequency, level - 1).truncate();
      final capped = min(raw, MAX_REVIEW_LIMIT);
      final limited =
          _limit > 0 && _limit < capped ? _limit : capped;
      return _LevelInterval(level, limited, _limit > 0 && raw > _limit);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = L10n.of(context);
    final intervals = _computeIntervals();

    final hasFrequencyError = widget.frequencyErrors != null &&
        widget.frequencyErrors!.isNotEmpty;
    final hasLimitError =
        widget.limitErrors != null && widget.limitErrors!.isNotEmpty;

    return Column(mainAxisSize: MainAxisSize.min, children: [
      // Hidden form fields for form save integration
      Offstage(
        child: Column(children: [
          FormField<double>(
            key: _frequencyFieldKey,
            initialValue: _frequency,
            onSaved: (_) => widget.onFrequencySaved(_frequency),
            builder: (state) => const SizedBox.shrink(),
          ),
          FormField<int>(
            key: _limitFieldKey,
            initialValue: _limit,
            onSaved: (_) => widget.onLimitSaved(_limit),
            builder: (state) => const SizedBox.shrink(),
          ),
        ]),
      ),

      // Frequency slider
      Row(children: [
        Icon(Icons.date_range_rounded,
            size: 20, color: theme.colorScheme.onSurface.withValues(alpha: 0.7)),
        const SizedBox(width: 8),
        Tooltip(
          message: l10n.t8('Account.reviewBase.summary'),
          child: Text(_frequencyLabel(context),
              style: theme.textTheme.bodyMedium),
        ),
        const Spacer(),
        Text(_frequency.toStringAsFixed(2),
            style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold)),
      ]),
      Slider(
        value: _frequency,
        min: _kMinFrequency,
        max: _kMaxFrequency,
        divisions: _kFrequencyDivisions,
        onChanged: (v) {
          setState(() {
            _frequency = (v * 20).round() / 20;
            _frequencyFieldKey.currentState?.didChange(_frequency);
          });
        },
      ),
      if (hasFrequencyError)
        Padding(
          padding: const EdgeInsets.only(left: 28),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(widget.frequencyErrors!.join('\n'),
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.error)),
          ),
        ),

      // Review limit slider
      Row(children: [
        Icon(Icons.event_rounded,
            size: 20, color: theme.colorScheme.onSurface.withValues(alpha: 0.7)),
        const SizedBox(width: 8),
        Tooltip(
          message: l10n.t8('Account.reviewLimit.summary'),
          child: Text(l10n.t8('Account.reviewLimit.title'),
              style: theme.textTheme.bodyMedium),
        ),
        const Spacer(),
        Text(
            _limit == 0 ? '∞' : '${_limit}d',
            style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold)),
      ]),
      Slider(
        value: _limitToSlider(_limit),
        min: 0.0,
        max: 1.0,
        divisions: 100,
        onChanged: (v) {
          setState(() {
            _limit = _sliderToLimit(v);
            _limitFieldKey.currentState?.didChange(_limit);
          });
        },
      ),
      if (hasLimitError)
        Padding(
          padding: const EdgeInsets.only(left: 28),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(widget.limitErrors!.join('\n'),
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.error)),
          ),
        ),

      // Preview chart
      SizedBox(
        height: 140,
        child: _buildChart(context, intervals, theme),
      ),
    ]);
  }

  Widget _buildChart(
      BuildContext context, List<_LevelInterval> intervals, ThemeData theme) {
    final primaryColor = theme.colorScheme.primary;
    final cappedColor = theme.colorScheme.tertiary;
    final textColor = theme.colorScheme.onSurface;

    final maxInterval = intervals
        .map((e) => e.days)
        .reduce((a, b) => a > b ? a : b);
    final effectiveMaxY =
        max((_limit > 0 ? max(_limit, maxInterval) : maxInterval) * 1.1, 10.0);

    final barGroups = intervals.map((iv) {
      return BarChartGroupData(
        x: iv.level,
        barRods: [
          BarChartRodData(
            toY: iv.days.toDouble(),
            color: iv.isCapped ? cappedColor : primaryColor,
            width: 14,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(3),
              topRight: Radius.circular(3),
            ),
          ),
        ],
      );
    }).toList();

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceEvenly,
        maxY: effectiveMaxY,
        minY: 0,
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            tooltipBorder: BorderSide.none,
            tooltipPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            tooltipMargin: 4,
            getTooltipColor: (_) =>
                theme.colorScheme.surface.withValues(alpha: 0.9),
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              return BarTooltipItem(
                '${rod.toY.round()}d',
                TextStyle(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 24,
              getTitlesWidget: (value, meta) {
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '${value.toInt()}',
                    style: TextStyle(
                      color: textColor.withValues(alpha: 0.6),
                      fontSize: 11,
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
                return Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Text(
                    value.toInt().toString(),
                    style: TextStyle(
                      color: textColor.withValues(alpha: 0.6),
                      fontSize: 11,
                    ),
                    textAlign: TextAlign.right,
                  ),
                );
              },
            ),
          ),
          topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(
          show: true,
          border: Border(
            bottom: BorderSide(
                color: textColor.withValues(alpha: 0.12), width: 1),
            left: BorderSide(
                color: textColor.withValues(alpha: 0.12), width: 1),
          ),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (value) => FlLine(
            color: textColor.withValues(alpha: 0.08),
            strokeWidth: 1,
            dashArray: [5, 5],
          ),
        ),
        extraLinesData: _limit > 0
            ? ExtraLinesData(horizontalLines: [
                HorizontalLine(
                  y: _limit.toDouble(),
                  color: cappedColor.withValues(alpha: 0.7),
                  strokeWidth: 2,
                  dashArray: [5, 5],
                ),
              ])
            : null,
        barGroups: barGroups,
      ),
      duration: const Duration(milliseconds: 150),
    );
  }
}

class _LevelInterval {
  final int level;
  final int days;
  final bool isCapped;

  const _LevelInterval(this.level, this.days, this.isCapped);
}
