import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/models/metrics/metrics.dart';

/// Displays stability metric with progress bar showing passage mastery progress
class StabilityWidget extends StatelessWidget {
  final StabilityMetricV1 metric;

  const StabilityWidget({
    required this.metric,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              L10n.of(context).t8('Collection.metricsStability'),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            // Progress bar showing mastery progress
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Container(
                height: 8,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                ),
                child: Row(
                  children: [
                    if (metric.mastered > 0)
                      Flexible(
                        flex: metric.mastered,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.secondary,
                            borderRadius: metric.inProgress == 0
                                ? const BorderRadius.only(
                                    topRight: Radius.circular(4),
                                    bottomRight: Radius.circular(4),
                                  )
                                : null,
                          ),
                        ),
                      ),
                    if (metric.inProgress > 0)
                      Flexible(
                        flex: metric.inProgress,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.tertiary,
                            borderRadius: const BorderRadius.only(
                              topRight: Radius.circular(4),
                              bottomRight: Radius.circular(4),
                            ),
                          ),
                        ),
                      ),
                    if (metric.pending > 0)
                      Flexible(
                        flex: metric.pending,
                        child: Container(
                          color: Colors.transparent,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Legend with counts and percentages
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildLegendItem(
                  context,
                  color: Theme.of(context).colorScheme.secondary,
                  label: L10n.of(context).t8('Collection.metricsStabilityMastered'),
                  count: metric.mastered,
                  percentage: metric.masteredPercentage,
                ),
                _buildLegendItem(
                  context,
                  color: Theme.of(context).colorScheme.tertiary,
                  label: L10n.of(context).t8('Collection.metricsStabilityInProgress'),
                  count: metric.inProgress,
                  percentage: metric.inProgressPercentage,
                ),
                _buildLegendItem(
                  context,
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  label: L10n.of(context).t8('Collection.metricsStabilityNew'),
                  count: metric.pending,
                  percentage: metric.pendingPercentage,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(
    BuildContext context, {
    required Color color,
    required String label,
    required int count,
    required double percentage,
  }) {
    return Expanded(
      child: Column(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '$count (${percentage.toStringAsFixed(0)}%)',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ],
      ),
    );
  }
}
