import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:remem_me/models/metrics/metrics.dart';

/// Displays progress metric with percentage bar and word counts
class ProgressWidget extends StatelessWidget {
  final ProgressMetricV1 metric;
  final double? avgPassageWords;

  const ProgressWidget({
    required this.metric,
    this.avgPassageWords,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final numberFormat = NumberFormat('#,###');
    const animationDuration = Duration(milliseconds: 800);
    const animationCurve = Curves.easeOutCubic;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              L10n.of(context).t8('Collection.metricsProgress'),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              L10n.of(context).t8('Collection.metricsProgressSubtitle'),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha: 0.7),
                  ),
            ),
            const SizedBox(height: 16),
            // Animated progress bar
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.0, end: metric.percentage / 100),
              duration: animationDuration,
              curve: animationCurve,
              builder: (context, value, child) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: 8,
                  backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Theme.of(context).colorScheme.secondary,
                  ),
                  borderRadius: BorderRadius.circular(4),
                );
              },
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Animated percentage
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0.0, end: metric.percentage),
                  duration: animationDuration,
                  curve: animationCurve,
                  builder: (context, value, child) {
                    return Text(
                      '${value.toStringAsFixed(1)}%',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.secondary,
                          ),
                    );
                  },
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Animated word counts
                    TweenAnimationBuilder<int>(
                      tween: IntTween(begin: 0, end: metric.wordsMemorized),
                      duration: animationDuration,
                      curve: animationCurve,
                      builder: (context, value, child) {
                        return Text(
                          '${numberFormat.format(value)} / ${numberFormat.format(metric.totalWords)} ${L10n.of(context).t8('Collection.metricsWords')}',
                          style: Theme.of(context).textTheme.bodyMedium,
                        );
                      },
                    ),
                    if (avgPassageWords != null && avgPassageWords! > 0) ...[
                      const SizedBox(height: 4),
                      // Animated passage count
                      TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: 0.0, end: metric.wordsMemorized / avgPassageWords!),
                        duration: animationDuration,
                        curve: animationCurve,
                        builder: (context, value, child) {
                          return Text(
                            L10n.of(context).t8('Collection.metricsPassages', [
                              '~ ${value.toStringAsFixed(1)} / ${(metric.totalWords / avgPassageWords!).round()}'
                            ]),
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha: 0.6),
                                ),
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
