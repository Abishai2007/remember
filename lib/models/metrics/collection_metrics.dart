import 'package:equatable/equatable.dart';
import 'progress_metric.dart';

/// Collection metrics with typed schema
/// Supports versioned metrics (V1, V2, etc.) for forward compatibility
class CollectionMetrics extends Equatable {
  // Progress metric (all versions)
  final ProgressMetricV1? progressV1;

  // Future metrics will be added here:
  // final StabilityMetricV1? stabilityV1;
  // final List<DifficultVerseItemV1>? difficultVersesV1;
  // final ActivityMetricV1? activityV1;

  const CollectionMetrics({
    this.progressV1,
  });

  /// Helper getters for cleaner widget code
  bool get hasProgress => progressV1 != null;
  bool get hasAnyMetrics => hasProgress;

  factory CollectionMetrics.fromJson(Map<String, dynamic> json) {
    return CollectionMetrics(
      progressV1: json['progress_v1'] != null
          ? ProgressMetricV1.fromJson(json['progress_v1'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (progressV1 != null) {
      json['progress_v1'] = progressV1!.toJson();
    }
    return json;
  }

  @override
  List<Object?> get props => [
        // Progress metric (all versions)
        progressV1,
      ];

  @override
  String toString() {
    return 'CollectionMetrics(progressV1: $progressV1)';
  }
}
