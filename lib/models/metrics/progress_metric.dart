import 'package:equatable/equatable.dart';

/// Progress metric V1 - tracks collective memorization progress
class ProgressMetricV1 extends Equatable {
  final double percentage;
  final int wordsMemorized;
  final int totalWords;

  const ProgressMetricV1({
    required this.percentage,
    required this.wordsMemorized,
    required this.totalWords,
  });

  factory ProgressMetricV1.fromJson(Map<String, dynamic> json) {
    return ProgressMetricV1(
      percentage: (json['percentage'] as num).toDouble(),
      wordsMemorized: json['words_memorized'] as int,
      totalWords: json['total_words'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'percentage': percentage,
      'words_memorized': wordsMemorized,
      'total_words': totalWords,
    };
  }

  @override
  List<Object?> get props => [percentage, wordsMemorized, totalWords];

  @override
  String toString() {
    return 'ProgressMetricV1(percentage: $percentage, '
        'wordsMemorized: $wordsMemorized, totalWords: $totalWords)';
  }
}
