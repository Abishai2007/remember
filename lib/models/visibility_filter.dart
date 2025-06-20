import 'package:app_core/app_core.dart';
import 'package:equatable/equatable.dart';

import 'models.dart';

abstract class VerseFilter extends Equatable {
  const VerseFilter();
  
  bool appliesTo(Verse verse);
  bool isIncluded(Verse verse);
  bool isExcluded(Verse verse);
}

class QueryFilter extends VerseFilter {
  final String query;

  const QueryFilter([this.query = '']);

  @override
  bool appliesTo(Verse verse) {
    return query.isEmpty ||
        verse.reference.toLowerCase().contains(query.toLowerCase()) ||
        verse.passage.toLowerCase().contains(query.toLowerCase()) ||
        verse.topic != null &&
            verse.topic!.toLowerCase().contains(query.toLowerCase());
  }
  
  @override
  bool isIncluded(Verse verse) => false; // Query filter doesn't include verses directly
  
  @override
  bool isExcluded(Verse verse) => false; // Query filter doesn't exclude verses directly

  @override
  String toString() => 'QueryFilter { query: $query }';

  @override
  List<Object?> get props => [query];
}

class ReviewedTodayFilter extends VerseFilter {
  final bool? reviewedToday;
  final LocalDate date;

  const ReviewedTodayFilter(this.date, [this.reviewedToday]);

  @override
  bool appliesTo(Verse verse) => true; // Handled by isIncluded/isExcluded

  @override
  bool isIncluded(Verse verse) {
    return reviewedToday == true && verse.review == date;
  }

  @override
  bool isExcluded(Verse verse) {
    return reviewedToday == false && verse.review == date;
  }

  @override
  String toString() => 'ReviewedTodayFilter { today: $date, reviewedToday: $reviewedToday }';

  @override
  List<Object?> get props => [date, reviewedToday];
}

class SharedFilter extends VerseFilter {
  final bool? shared;

  const SharedFilter([this.shared]);

  @override
  bool appliesTo(Verse verse) => true; // Handled by isIncluded/isExcluded

  @override
  bool isIncluded(Verse verse) {
    return shared == true && verse.shared != null;
  }

  @override
  bool isExcluded(Verse verse) {
    return shared == false && verse.shared != null;
  }

  @override
  String toString() => 'SharedFilter { shared: $shared }';

  @override
  List<Object?> get props => [shared];
}
