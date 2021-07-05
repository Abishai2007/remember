import 'package:equatable/equatable.dart';
import 'package:remem_me/models/models.dart';

abstract class FilteredVersesState extends Equatable {
  const FilteredVersesState();

  @override
  List<Object> get props => [];
}

class FilterInProgress extends FilteredVersesState {}

class FilterFailure extends FilteredVersesState {}

class FilteredVersesLoadSuccess extends FilteredVersesState {
  final List<Verse> filteredVerses;
  final VisibilityFilter activeFilter;

  const FilteredVersesLoadSuccess({
    this.filteredVerses,
    this.activeFilter,
  });

  @override
  List<Object> get props => [filteredVerses, activeFilter];

  FilteredVersesLoadSuccess copyWith({
    List<Verse> filteredVerses,
    VisibilityFilter activeFilter,
  }) =>
      FilteredVersesLoadSuccess(
        filteredVerses: filteredVerses ?? this.filteredVerses,
        activeFilter: activeFilter ?? this.activeFilter,
      );

  @override
  String toString() {
    return 'FilteredVersesLoadSuccess { filteredVerses: '
        '${filteredVerses.length}, activeFilter: $activeFilter }';
  }
}
