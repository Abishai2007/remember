import 'package:equatable/equatable.dart';

/// Activity metric V1 - tracks group activity over a period
class ActivityMetricV1 extends Equatable {
  final int avgDailyWords;
  final double participationRate;
  final int periodDays;

  const ActivityMetricV1({
    required this.avgDailyWords,
    required this.participationRate,
    required this.periodDays,
  });

  factory ActivityMetricV1.fromJson(Map<String, dynamic> json) {
    return ActivityMetricV1(
      avgDailyWords: json['avg_daily_words'] as int,
      participationRate: (json['participation_rate'] as num).toDouble(),
      periodDays: json['period_days'] as int,
    );
  }

  /// Participation rate as percentage (0.685 -> 68.5)
  double get participationRatePercentage => participationRate * 100;

  @override
  List<Object?> get props => [avgDailyWords, participationRate, periodDays];

  @override
  String toString() {
    return 'ActivityMetricV1(avgDailyWords: $avgDailyWords, '
        'participationRate: $participationRate, periodDays: $periodDays)';
  }
}
