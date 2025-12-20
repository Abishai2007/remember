import 'package:equatable/equatable.dart';
import 'progress_metric.dart';
import 'stability_metric.dart';
import 'difficult_verse_item.dart';
import 'activity_metric.dart';

/// Collection metrics with typed schema
/// Supports versioned metrics (V1, V2, etc.) for forward compatibility
class CollectionMetrics extends Equatable {
  // Progress metric (all versions)
  final ProgressMetricV1? progressV1;

  // Stability metric
  final StabilityMetricV1? stabilityV1;

  // Difficult verses metric
  final List<DifficultVerseItemV1>? difficultVersesV1;

  // Activity metric
  final ActivityMetricV1? activityV1;

  const CollectionMetrics({
    this.progressV1,
    this.stabilityV1,
    this.difficultVersesV1,
    this.activityV1,
  });

  /// Helper getters for cleaner widget code
  bool get hasProgress => progressV1 != null;
  bool get hasStability => stabilityV1 != null;
  bool get hasDifficultVerses => difficultVersesV1 != null && difficultVersesV1!.isNotEmpty;
  bool get hasActivity => activityV1 != null;

  factory CollectionMetrics.fromJson(Map<String, dynamic> json) {
    return CollectionMetrics(
      progressV1: json['progress_v1'] != null
          ? ProgressMetricV1.fromJson(json['progress_v1'] as Map<String, dynamic>)
          : null,
      stabilityV1: json['stability_v1'] != null
          ? StabilityMetricV1.fromJson(json['stability_v1'] as Map<String, dynamic>)
          : null,
      difficultVersesV1: json['difficult_verses_v1'] != null
          ? (json['difficult_verses_v1'] as List)
              .map((item) => DifficultVerseItemV1.fromJson(item as Map<String, dynamic>))
              .toList()
          : null,
      activityV1: json['activity_v1'] != null
          ? ActivityMetricV1.fromJson(json['activity_v1'] as Map<String, dynamic>)
          : null,
    );
  }

  @override
  List<Object?> get props => [
        // Progress metric (all versions)
        progressV1,
        // Stability metric
        stabilityV1,
        // Difficult verses
        difficultVersesV1,
        // Activity metric
        activityV1,
      ];

  @override
  String toString() {
    return 'CollectionMetrics(progressV1: $progressV1, stabilityV1: $stabilityV1, '
        'difficultVersesV1: $difficultVersesV1, activityV1: $activityV1)';
  }
}
