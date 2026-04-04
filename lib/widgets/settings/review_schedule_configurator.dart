import 'dart:math';

import 'package:app_core/app_core.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

const double _kMinFrequency = 1.25;
const double _kMaxFrequency = 3.0;
const int _kFrequencyDivisions = 35; // step = 0.05
const int _kMinReviewLimit = 1;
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
    _frequency = widget.initialFrequency.clamp(_kMinFrequency, _kMaxFrequency);
    _frequency = (_frequency * 20).round() / 20;
    _limit = widget.initialLimit.clamp(_kMinReviewLimit, MAX_REVIEW_LIMIT);
  }

  String _frequencyLabel(BuildContext context) {
    final l10n = L10n.of(context);
    if (_frequency < 1.40) return l10n.t8('Frequency.veryOften');
    if (_frequency < 1.65) return l10n.t8('Frequency.often');
    if (_frequency < 2.25) return l10n.t8('Frequency.normally');
    if (_frequency < 2.75) return l10n.t8('Frequency.rarely');
    return l10n.t8('Frequency.veryRarely');
  }

  double _limitToSlider(int limit) {
    final clamped = limit.clamp(_kMinReviewLimit, MAX_REVIEW_LIMIT);
    return sqrt(
        (clamped - _kMinReviewLimit) / (MAX_REVIEW_LIMIT - _kMinReviewLimit));
  }

  int _sliderToLimit(double value) {
    final range = MAX_REVIEW_LIMIT - _kMinReviewLimit;
    return (value * value * range + _kMinReviewLimit)
        .round()
        .clamp(_kMinReviewLimit, MAX_REVIEW_LIMIT);
  }

  List<_LevelInterval> _computeIntervals() {
    final intervals = <_LevelInterval>[];
    for (var i = 0; i < _kLevelCount; i++) {
      final level = i + 1;
      final raw = pow(_frequency, level - 1).truncate();
      final effective = min(raw, _limit);
      intervals.add(_LevelInterval(level, effective));
      if (raw >= _limit) break;
    }
    return intervals;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context);
    final intervals = _computeIntervals();

    final hasFrequencyError =
        widget.frequencyErrors != null && widget.frequencyErrors!.isNotEmpty;
    final hasLimitError =
        widget.limitErrors != null && widget.limitErrors!.isNotEmpty;

    final valueStyle = theme.textTheme.titleMedium;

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
      InputDecorator(
        decoration: DefaultInputDecoration(
          iconData: Icons.date_range_rounded,
          labelText: '${l10n.t8('Account.reviewBase.title')}: '
              '${_frequencyLabel(context)}',
          helperText: l10n.t8('Account.reviewBase.summary'),
        ).copyWith(
          suffixIcon: Padding(
            padding: const EdgeInsets.only(top: 12, right: 12),
            child: Text(_frequency.toStringAsFixed(2), style: valueStyle),
          ),
          suffixIconConstraints:
              const BoxConstraints(minWidth: 0, minHeight: 0),
          errorText:
              hasFrequencyError ? widget.frequencyErrors!.join('\n') : null,
        ),
        child: SliderTheme(
          data: SliderTheme.of(context).copyWith(
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
          ),
          child: Slider(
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
        ),
      ),
      const SizedBox(height: 16.0),

      // Review limit slider
      InputDecorator(
        decoration: DefaultInputDecoration(
          iconData: Icons.event_rounded,
          labelText: '${l10n.t8('Account.reviewLimit.title')} '
              '(${l10n.t8('Days.label')})',
          helperText: l10n.t8('Account.reviewLimit.summary'),
        ).copyWith(
          suffixIcon: Padding(
            padding: const EdgeInsets.only(top: 12, right: 12),
            child: Text('$_limit', style: valueStyle),
          ),
          suffixIconConstraints:
              const BoxConstraints(minWidth: 0, minHeight: 0),
          errorText: hasLimitError ? widget.limitErrors!.join('\n') : null,
        ),
        child: SliderTheme(
          data: SliderTheme.of(context).copyWith(
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
          ),
          child: Slider(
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
        ),
      ),

      // Preview chart
      SizedBox(
        height: 180,
        child: _buildChart(context, intervals),
      ),
    ]);
  }

  Widget _buildChart(BuildContext context, List<_LevelInterval> intervals) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;
    final textColor = theme.colorScheme.onSurface;

    final maxInterval =
        intervals.map((e) => e.days).reduce((a, b) => a > b ? a : b);

    // Sqrt scale: compresses high values while keeping low ones visible.
    final useSqrt = maxInterval > 20;
    double toY(int days) => useSqrt ? sqrt(days.toDouble()) : days.toDouble();
    int fromY(double y) => useSqrt ? (y * y).round() : y.round();

    final rawMaxY = toY(maxInterval);
    // Add extra top padding for bar labels
    final effectiveMaxY = max(rawMaxY * 1.25, useSqrt ? 2.0 : 10.0);

    final barGroups = intervals.map((iv) {
      return BarChartGroupData(
        x: iv.level,
        barRods: [
          BarChartRodData(
            toY: toY(iv.days),
            color: primaryColor,
            width: 14,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(3),
              topRight: Radius.circular(3),
            ),
          ),
        ],
        showingTooltipIndicators: [0],
      );
    }).toList();

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceEvenly,
        maxY: effectiveMaxY,
        minY: 0,
        barTouchData: BarTouchData(
          enabled: false,
          touchTooltipData: BarTouchTooltipData(
            tooltipBorder: BorderSide.none,
            tooltipPadding: EdgeInsets.zero,
            tooltipMargin: 2,
            getTooltipColor: (_) => Colors.transparent,
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              return BarTooltipItem(
                fromY(rod.toY).toString(),
                TextStyle(
                  color: textColor.withValues(alpha: 0.7),
                  fontSize: 10,
                ),
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            axisNameWidget: Text(l10n.t8('Verse.level'),
                style: TextStyle(
                    color: textColor.withValues(alpha: 0.5), fontSize: 11)),
            axisNameSize: 18,
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 20,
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
            axisNameWidget: Text(l10n.t8('Days.label'),
                style: TextStyle(
                    color: textColor.withValues(alpha: 0.5), fontSize: 11)),
            axisNameSize: 18,
            sideTitles: const SideTitles(showTitles: false),
          ),
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(
          show: true,
          border: Border(
            bottom:
                BorderSide(color: textColor.withValues(alpha: 0.12), width: 1),
            left: BorderSide.none,
          ),
        ),
        gridData: const FlGridData(show: false),
        barGroups: barGroups,
      ),
      duration: Duration.zero,
    );
  }
}

class _LevelInterval {
  final int level;
  final int days;

  const _LevelInterval(this.level, this.days);
}
