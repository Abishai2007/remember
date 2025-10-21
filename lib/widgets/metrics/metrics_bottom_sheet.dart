import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/models/metrics/metrics.dart';
import 'package:remem_me/util/build_context.dart';
import 'package:remem_me/widgets/metrics/activity_widget.dart';
import 'package:remem_me/widgets/metrics/difficult_verses_widget.dart';
import 'package:remem_me/widgets/metrics/progress_widget.dart';
import 'package:remem_me/widgets/metrics/stability_widget.dart';
import 'package:remem_me/widgets/metrics/unknown_metric_widget.dart';

/// Bottom sheet displaying collection metrics
class MetricsBottomSheet extends StatelessWidget {
  final MetricsResponse metricsResponse;
  final int subscriberCount;

  const MetricsBottomSheet({
    required this.metricsResponse,
    required this.subscriberCount,
    super.key,
  });

  /// Show the metrics bottom sheet
  static Future<void> show(
    BuildContext context,
    MetricsResponse metricsResponse, {
    required int subscriberCount,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => MetricsBottomSheet(
        metricsResponse: metricsResponse,
        subscriberCount: subscriberCount,
      ),
    );
  }

  /// Calculate initial sheet size based on screen size
  static double _getInitialSize(BuildContext context) {
    final size = screenSize(context);
    switch (size) {
      case ScreenSize.small:
        return 0.7;  // 70% for mobile
      case ScreenSize.medium:
        return 0.85; // 85% for tablets
      case ScreenSize.large:
        return 0.9;  // 90% for desktops
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: _getInitialSize(context),
      minChildSize: 0.4,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        return Column(
          children: [
            // Drag handle
            Container(
              margin: const EdgeInsets.only(top: 8, bottom: 4),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    L10n.of(context).t8('Collection.metrics'),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    L10n.of(context).t8('Collection.metricsParticipants',
                        ['$subscriberCount']),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                        ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            // Metrics content
            Expanded(
              child: SingleChildScrollView(
                controller: scrollController,
                padding: const EdgeInsets.all(16.0),
                child: _buildMetrics(context),
              ),
            ),
          ],
        );
      },
    );
  }

  /// Build metrics widgets with DRY pattern
  Widget _buildMetrics(BuildContext context) {
    final widgets = <Widget>[];

    // Helper function to add metrics with automatic spacing
    void addMetric(Widget? widget) {
      if (widget == null) return;
      if (widgets.isNotEmpty) {
        widgets.add(const SizedBox(height: 16));
      }
      widgets.add(widget);
    }

    final metrics = metricsResponse.metrics;

    // Add progress metric if available
    addMetric(
      metrics?.hasProgress == true
          ? ProgressWidget(metric: metrics!.progressV1!)
          : null,
    );

    // Add stability metric if available
    addMetric(
      metrics?.hasStability == true
          ? StabilityWidget(metric: metrics!.stabilityV1!)
          : null,
    );

    // Add difficult verses metric if available
    addMetric(
      metrics?.hasDifficultVerses == true
          ? DifficultVersesWidget(verses: metrics!.difficultVersesV1!)
          : null,
    );

    // Add activity metric if available
    addMetric(
      metrics?.hasActivity == true
          ? ActivityWidget(metric: metrics!.activityV1!)
          : null,
    );

    // Add unknown metrics banner if present
    if (metricsResponse.hasUnknownMetrics) {
      addMetric(const UnknownMetricWidget());
    }

    // Show message if no metrics available
    if (widgets.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Text(
            L10n.of(context).t8('Collection.metricsNotAvailable'),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).textTheme.bodyLarge?.color?.withOpacity(0.5),
                ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: widgets,
    );
  }
}
