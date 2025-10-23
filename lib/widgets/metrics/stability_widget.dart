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
            // Animated progress bar showing mastery progress
            LayoutBuilder(
              builder: (context, constraints) {
                const animationDuration = Duration(milliseconds: 800);
                const animationCurve = Curves.easeOutCubic;
                final totalWidth = constraints.maxWidth;

                return TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0.0, end: 1.0),
                  duration: animationDuration,
                  curve: animationCurve,
                  builder: (context, progress, child) {
                    // Calculate animated widths
                    final masteredWidth = totalWidth * (metric.masteredPercentage / 100) * progress;
                    final inProgressWidth = totalWidth * (metric.inProgressPercentage / 100) * progress;
                    // Pending shrinks from 100% to its actual percentage
                    final pendingPercentage = 100.0 - (100.0 - metric.pendingPercentage) * progress;
                    final pendingWidth = totalWidth * (pendingPercentage / 100);

                    return ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Container(
                        height: 8,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surfaceContainerHighest,
                        ),
                        child: Stack(
                          children: [
                            // InProgress - positioned with overlap
                            if (metric.inProgress > 0)
                              Positioned(
                                left: masteredWidth > 4 ? masteredWidth - 4 : masteredWidth,
                                child: Container(
                                  width: inProgressWidth + (masteredWidth > 4 ? 4 : 0),
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).colorScheme.secondary,
                                    borderRadius: const BorderRadius.only(
                                      topRight: Radius.circular(4),
                                      bottomRight: Radius.circular(4),
                                    ),
                                  ),
                                ),
                              ),
                            // Mastered - on top with rounded corners
                            if (metric.mastered > 0)
                              Positioned(
                                left: 0,
                                child: Container(
                                  width: masteredWidth,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).brightness == Brightness.light
                                        ? FlatDark.cyan
                                        : Flat.cyan,
                                    borderRadius: const BorderRadius.only(
                                      topRight: Radius.circular(4),
                                      bottomRight: Radius.circular(4),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 12),
            // Legend with counts and percentages
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildLegendItem(
                  context,
                  color: Theme.of(context).brightness == Brightness.light
                      ? FlatDark.cyan
                      : Flat.cyan,
                  label: L10n.of(context).t8('Collection.metricsStabilityMastered'),
                  count: metric.mastered,
                  percentage: metric.masteredPercentage,
                  beginCount: 0,
                  beginPercentage: 0.0,
                ),
                _buildLegendItem(
                  context,
                  color: Theme.of(context).colorScheme.secondary,
                  label: L10n.of(context).t8('Collection.metricsStabilityInProgress'),
                  count: metric.inProgress,
                  percentage: metric.inProgressPercentage,
                  beginCount: 0,
                  beginPercentage: 0.0,
                ),
                _buildLegendItem(
                  context,
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  label: L10n.of(context).t8('Collection.metricsStabilityNew'),
                  count: metric.pending,
                  percentage: metric.pendingPercentage,
                  beginCount: metric.total,
                  beginPercentage: 100.0,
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
    required int beginCount,
    required double beginPercentage,
  }) {
    const animationDuration = Duration(milliseconds: 800);
    const animationCurve = Curves.easeOutCubic;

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
          // Animate both count and percentage
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.0, end: 1.0),
            duration: animationDuration,
            curve: animationCurve,
            builder: (context, progress, child) {
              final animatedCount = (beginCount + (count - beginCount) * progress).round();
              final animatedPercentage = beginPercentage + (percentage - beginPercentage) * progress;

              return Text(
                '$animatedCount (${animatedPercentage.toStringAsFixed(0)}%)',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              );
            },
          ),
        ],
      ),
    );
  }
}
