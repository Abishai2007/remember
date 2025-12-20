import 'package:equatable/equatable.dart';
import 'collection_metrics.dart';

/// Response from the metrics endpoint (flat structure)
/// Contains metrics data with unknown metric detection
/// Subscriber count is now part of Collection model from collection detail endpoint
class MetricsResponse extends Equatable {
  final CollectionMetrics? metrics;
  final bool hasUnknownMetrics;

  const MetricsResponse({
    this.metrics,
    this.hasUnknownMetrics = false,
  });

  /// Known metrics in V1 schema
  static const _knownMetricsV1 = {
    'progress_v1',
    'stability_v1',
    'difficult_verses_v1',
    'activity_v1',
  };

  factory MetricsResponse.fromJson(Map<String, dynamic> json) {
    // Parse flat structure - metrics are at top level
    final hasUnknown = _checkForUnknownMetrics(json);

    return MetricsResponse(
      metrics: CollectionMetrics.fromJson(json),
      hasUnknownMetrics: hasUnknown,
    );
  }

  /// Check if the response contains any unknown metric keys
  static bool _checkForUnknownMetrics(Map<String, dynamic> json) {
    return json.keys.any((key) => !_knownMetricsV1.contains(key));
  }

  @override
  List<Object?> get props => [metrics, hasUnknownMetrics];

  @override
  String toString() {
    return 'MetricsResponse(metrics: $metrics, hasUnknownMetrics: $hasUnknownMetrics)';
  }
}
