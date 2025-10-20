import 'package:equatable/equatable.dart';
import 'collection_metrics.dart';

/// Response from the metrics endpoint
/// Contains subscriber count and metrics data with unknown metric detection
class MetricsResponse extends Equatable {
  final int subscriberCount;
  final CollectionMetrics? metrics;
  final bool hasUnknownMetrics;

  const MetricsResponse({
    required this.subscriberCount,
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
    final metricsJson = json['metrics'] as Map<String, dynamic>?;
    final hasUnknown = _checkForUnknownMetrics(metricsJson);

    return MetricsResponse(
      subscriberCount: json['subscriber_count'] as int,
      metrics: metricsJson != null
          ? CollectionMetrics.fromJson(metricsJson)
          : null,
      hasUnknownMetrics: hasUnknown,
    );
  }

  /// Check if the metrics object contains any unknown metric keys
  static bool _checkForUnknownMetrics(Map<String, dynamic>? metricsJson) {
    if (metricsJson == null) return false;
    return metricsJson.keys.any((key) => !_knownMetricsV1.contains(key));
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'subscriber_count': subscriberCount,
    };
    if (metrics != null) {
      json['metrics'] = metrics!.toJson();
    }
    return json;
  }

  @override
  List<Object?> get props => [subscriberCount, metrics, hasUnknownMetrics];

  @override
  String toString() {
    return 'MetricsResponse(subscriberCount: $subscriberCount, '
        'metrics: $metrics, hasUnknownMetrics: $hasUnknownMetrics)';
  }
}
