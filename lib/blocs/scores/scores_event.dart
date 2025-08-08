import 'package:app_core/app_core.dart';
import 'package:repository/repository.dart';

import '../entities/entities_event.dart';

class OldScoresDeleted extends EntitiesEvent<ScoreEntity> {
  final LocalDate cutoffDate;

  const OldScoresDeleted(this.cutoffDate);

  @override
  List<Object?> get props => [cutoffDate];

  @override
  String toString() => 'OldScoresDeleted { cutoffDate: $cutoffDate }';
}