import 'package:equatable/equatable.dart';

/// Stability metric V1 - tracks verse mastery distribution
class StabilityMetricV1 extends Equatable {
  final int mastered;
  final int inProgress;
  final int pending;

  const StabilityMetricV1({
    required this.mastered,
    required this.inProgress,
    required this.pending,
  });

  factory StabilityMetricV1.fromJson(Map<String, dynamic> json) {
    return StabilityMetricV1(
      mastered: json['mastered'] as int,
      inProgress: json['in_progress'] as int,
      pending: json['pending'] as int,
    );
  }

  /// Total number of verses
  int get total => mastered + inProgress + pending;

  /// Percentage of verses that are mastered
  double get masteredPercentage => total > 0 ? (mastered / total) * 100 : 0.0;

  /// Percentage of verses that are in progress
  double get inProgressPercentage => total > 0 ? (inProgress / total) * 100 : 0.0;

  /// Percentage of verses that are pending
  double get pendingPercentage => total > 0 ? (pending / total) * 100 : 0.0;

  @override
  List<Object?> get props => [mastered, inProgress, pending];

  @override
  String toString() {
    return 'StabilityMetricV1(mastered: $mastered, '
        'inProgress: $inProgress, pending: $pending)';
  }
}
