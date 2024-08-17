import 'package:app_core/app_core.dart';
import 'package:equatable/equatable.dart';

import 'models.dart';


abstract class VisibilityFilter extends Equatable {
  const VisibilityFilter();

  bool appliesTo(Verse verse);
}

class QueryFilter extends VisibilityFilter {
  final String query;

  const QueryFilter([this.query = '']);

  @override
  String toString() =>
      'QueryFilter { query: $query }';

  @override
  bool appliesTo(Verse verse) {
    return query.isEmpty ||
        verse.reference.toLowerCase().contains(query.toLowerCase()) ||
        verse.passage.toLowerCase().contains(query.toLowerCase()) ||
        verse.topic != null &&
            verse.topic!.toLowerCase().contains(query.toLowerCase());
  }

  @override
  List<Object?> get props => [query];
}


class ReviewedTodayFilter extends VisibilityFilter {
  final bool? reviewedToday;

  const ReviewedTodayFilter([this.reviewedToday]);

  @override
  String toString() =>
      'ReviewedTodayFilter { reviewedToday: $reviewedToday }';

  @override
  bool appliesTo(Verse verse) {
    final today = DateService().today;
    return reviewedToday == null ||
        reviewedToday == true && verse.review == today ||
        reviewedToday == false && verse.review != today;
  }

  @override
  List<Object?> get props => [reviewedToday];
}
