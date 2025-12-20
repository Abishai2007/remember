import 'package:app_core/app_core.dart';
import 'package:equatable/equatable.dart';

/// Difficult verse item V1 - represents a single difficult verse with metadata
class DifficultVerseItemV1 extends Equatable {
  final int verseId;
  final String reference;
  final String passagePreview;
  final double difficultyScore;

  const DifficultVerseItemV1({
    required this.verseId,
    required this.reference,
    required this.passagePreview,
    required this.difficultyScore,
  });

  factory DifficultVerseItemV1.fromJson(Map<String, dynamic> json) {
    return DifficultVerseItemV1(
      verseId: json['verse_id'] as int,
      reference: json['reference'] as String,
      passagePreview: TextUtil.stripMarkup(json['passage_preview'] as String),
      difficultyScore: (json['difficulty_score'] as num).toDouble(),
    );
  }

  /// Difficulty score as percentage (0.82 -> 82.0)
  double get difficultyPercentage => difficultyScore * 100;

  @override
  List<Object?> get props => [verseId, reference, passagePreview, difficultyScore];

  @override
  String toString() {
    return 'DifficultVerseItemV1(verseId: $verseId, reference: $reference, '
        'passagePreview: $passagePreview, difficultyScore: $difficultyScore)';
  }
}
