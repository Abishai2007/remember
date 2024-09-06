import 'package:equatable/equatable.dart';
import 'package:remem_me/models/models.dart';
import 'package:time_machine/time_machine.dart';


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


class SearchFilterUpdated extends FilteredVersesEvent {
  final String query;

  const SearchFilterUpdated(this.query);

  @override
  List<Object?> get props => [query];

  @override
  String toString() => 'SearchFilterUpdated { query: $query }';
}


class ReviewedTodayFilterUpdated extends FilteredVersesEvent {
  final bool? value;

  const ReviewedTodayFilterUpdated(this.value);

  @override
  List<Object?> get props => [value];

  @override
  String toString() => 'ReviewedTodayFilterUpdated { value: $value }';
}


class TaggedVersesLoaded extends FilteredVersesEvent {
  final List<Verse> verses;

  const TaggedVersesLoaded(this.verses);

  @override
  List<Object?> get props => [verses];

  @override
  String toString() => 'TaggedVersesLoaded { verses: ${verses.length} }';
}
