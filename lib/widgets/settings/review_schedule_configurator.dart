import 'dart:math';

import 'package:app_core/app_core.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:remem_me/util/util.dart';

const double _kMinFrequency = 1.25;
const double _kMaxFrequency = 3.0;
const int _kFrequencyDivisions = 35; // step = 0.05
const int _kMinReviewLimit = 1;
const int _kLevelCount = 12;
const double _kSliderWidth = 150.0;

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
  late TextEditingController _frequencyController;
  late TextEditingController _limitController;

  @override
  void initState() {
    super.initState();
    _frequency = widget.initialFrequency.clamp(_kMinFrequency, _kMaxFrequency);
    _frequency = (_frequency * 20).round() / 20;
    _limit = widget.initialLimit.clamp(_kMinReviewLimit, MAX_REVIEW_LIMIT);
    _frequencyController =
        TextEditingController(text: _frequency.toStringAsFixed(2));
    _limitController = TextEditingController(text: '$_limit');
  }

  @override
  void dispose() {
    _frequencyController.dispose();
    _limitController.dispose();
    super.dispose();
  }

  // Thresholds are midpoints between the 5 preset values (1.25, 1.5, 2.0, 2.5, 3.0)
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

  void _onFrequencyTextChanged(String text) {
    final parsed = double.tryParse(text);
    if (parsed == null) return;
    final clamped = parsed.clamp(_kMinFrequency, _kMaxFrequency);
    final snapped = (clamped * 20).round() / 20;
    setState(() => _frequency = snapped);
  }

  void _onFrequencyTextSubmitted(String text) {
    // Re-format the text field to the canonical value
    _frequencyController.text = _frequency.toStringAsFixed(2);
  }

  void _onLimitTextChanged(String text) {
    final parsed = int.tryParse(text);
    if (parsed == null) return;
    setState(() {
      _limit = parsed.clamp(_kMinReviewLimit, MAX_REVIEW_LIMIT);
    });
  }

  void _onLimitTextSubmitted(String text) {
    _limitController.text = '$_limit';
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

  Widget _buildSlider({
    required double value,
    required double min,
    required double max,
    int? divisions,
    required ValueChanged<double> onChanged,
  }) {
    return SizedBox(
      width: _kSliderWidth,
      child: SliderTheme(
        data: SliderTheme.of(context).copyWith(
          overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
        ),
        child: Slider(
          value: value,
          min: min,
          max: max,
          divisions: divisions,
          onChanged: onChanged,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final intervals = _computeIntervals();

    final hasFrequencyError =
        widget.frequencyErrors != null && widget.frequencyErrors!.isNotEmpty;
    final hasLimitError =
        widget.limitErrors != null && widget.limitErrors!.isNotEmpty;

    return Column(mainAxisSize: MainAxisSize.min, children: [
      // Frequency: TextFormField with slider as prefix
      Focus(
        onFocusChange: (hasFocus) {
          if (!hasFocus) _onFrequencyTextSubmitted(_frequencyController.text);
        },
        child: TextFormField(
          controller: _frequencyController,
          textAlign: TextAlign.end,
          decoration: DefaultInputDecoration(
            iconData: Icons.date_range_rounded,
            labelText: '${l10n.t8('Account.reviewBase.title')}: '
                '${_frequencyLabel(context)}',
            helperText: l10n.t8('Account.reviewBase.summary'),
          ).copyWith(
            counterText: '',
            prefix: _buildSlider(
              value: _frequency,
              min: _kMinFrequency,
              max: _kMaxFrequency,
              divisions: _kFrequencyDivisions,
              onChanged: (v) {
                final snapped = (v * 20).round() / 20;
                setState(() => _frequency = snapped);
                _frequencyController.text = snapped.toStringAsFixed(2);
              },
            ),
            errorText:
                hasFrequencyError ? widget.frequencyErrors!.join('\n') : null,
          ),
          keyboardType:
              const TextInputType.numberWithOptions(decimal: true),
          maxLength: 4,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*$')),
          ],
          onChanged: _onFrequencyTextChanged,
          onFieldSubmitted: _onFrequencyTextSubmitted,
          onSaved: (_) => widget.onFrequencySaved(_frequency),
        ),
      ),
      const SizedBox(height: 16.0),

      // Limit: TextFormField with slider as prefix
      Focus(
        onFocusChange: (hasFocus) {
          if (!hasFocus) _onLimitTextSubmitted(_limitController.text);
        },
        child: TextFormField(
          controller: _limitController,
          textAlign: TextAlign.end,
          decoration: DefaultInputDecoration(
            iconData: Icons.event_rounded,
            labelText: '${l10n.t8('Account.reviewLimit.title')} '
                '(${l10n.t8('Days.label')})',
            helperText: l10n.t8('Account.reviewLimit.summary'),
          ).copyWith(
            counterText: '',
            prefix: _buildSlider(
              value: _limitToSlider(_limit),
              min: 0.0,
              max: 1.0,
              divisions: 100,
              onChanged: (v) {
                final limit = _sliderToLimit(v);
                setState(() => _limit = limit);
                _limitController.text = '$limit';
              },
            ),
            errorText: hasLimitError ? widget.limitErrors!.join('\n') : null,
          ),
          keyboardType: TextInputType.number,
          maxLength: 3,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
          ],
          onChanged: _onLimitTextChanged,
          onFieldSubmitted: _onLimitTextSubmitted,
          onSaved: (_) => widget.onLimitSaved(_limit),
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
    final textColor = theme.colorScheme.onSurface;
    final rtl = isRtl(context);

    final maxInterval =
        intervals.map((e) => e.days).reduce((a, b) => a > b ? a : b);

    final useSqrt = maxInterval > 20;
    double toY(int days) => useSqrt ? sqrt(days.toDouble()) : days.toDouble();
    int fromY(double y) => useSqrt ? (y * y).round() : y.round();

    final rawMaxY = toY(maxInterval);
    final effectiveMaxY = max(rawMaxY * 1.25, useSqrt ? 2.0 : 10.0);

    final barGroups = intervals.map((iv) {
      return BarChartGroupData(
        x: iv.level,
        barRods: [
          BarChartRodData(
            toY: toY(iv.days),
            color: theme.colorScheme.outline,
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

    final daysAxis = AxisTitles(
      axisNameWidget: Text(l10n.t8('Days.label'),
          style: TextStyle(
              color: textColor.withValues(alpha: 0.5), fontSize: 11)),
      axisNameSize: 18,
      sideTitles: const SideTitles(showTitles: false),
    );
    const hiddenAxis = AxisTitles(sideTitles: SideTitles(showTitles: false));

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceEvenly,
        maxY: effectiveMaxY,
        minY: 0,
        // enabled: false disables user touch; showingTooltipIndicators on
        // each bar group forces permanent labels. The tooltip config styles them.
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
                textDirection: Directionality.of(context),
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
          leftTitles: rtl ? hiddenAxis : daysAxis,
          topTitles: hiddenAxis,
          rightTitles: rtl ? daysAxis : hiddenAxis,
        ),
        borderData: FlBorderData(
          show: true,
          border: Border(
            bottom:
                BorderSide(color: textColor.withValues(alpha: 0.12), width: 1),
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
