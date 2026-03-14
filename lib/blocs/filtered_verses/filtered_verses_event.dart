import 'package:app_core/app_core.dart';
import 'package:equatable/equatable.dart';
import 'package:remem_me/models/models.dart';



abstract class FilteredVersesEvent extends Equatable {
  const FilteredVersesEvent();

  @override
  List<Object?> get props => [];
}


class FilteredVersesReloaded extends FilteredVersesEvent {}
class TaggingFailed extends FilteredVersesEvent {}
class TaggedVersesUpdated extends FilteredVersesEvent {}


class DateChanged extends FilteredVersesEvent {
  final LocalDate today;

  const DateChanged(this.today);

  @override
  List<Object?> get props => [today];

  @override
  String toString() => 'DateChanged { today: $today }';
}


abstract class FilterUpdated extends FilteredVersesEvent {
  const FilterUpdated();
}


class SearchFilterUpdated extends FilterUpdated {
  final String query;

  const SearchFilterUpdated(this.query);

  @override
  List<Object?> get props => [query];

  @override
  String toString() => 'SearchFilterUpdated { query: $query }';
}


class ReviewedTodayFilterUpdated extends FilterUpdated {
  final bool? value;

  const ReviewedTodayFilterUpdated(this.value);

  @override
  List<Object?> get props => [value];

  @override
  String toString() => 'ReviewedTodayFilterUpdated { value: $value }';
}


class SharedFilterUpdated extends FilterUpdated {
  final bool? value;

  const SharedFilterUpdated(this.value);

  @override
  List<Object?> get props => [value];

  @override
  String toString() => 'SharedFilterUpdated { value: $value }';
}


class FiltersReset extends FilteredVersesEvent {}


class TaggedVersesLoaded extends FilteredVersesEvent {
  final List<Verse> verses;

  const TaggedVersesLoaded(this.verses);

  @override
  List<Object?> get props => [verses];

  @override
  String toString() => 'TaggedVersesLoaded { verses: ${verses.length} }';
}
