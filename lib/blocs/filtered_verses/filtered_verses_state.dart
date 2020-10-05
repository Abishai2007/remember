import 'package:equatable/equatable.dart';
import 'package:flutter_verses/models/models.dart';

abstract class FilteredVersesState extends Equatable {
  const FilteredVersesState();

  @override
  List<Object> get props => [];
}

class FilteredVersesLoadInProgress extends FilteredVersesState {}

class FilteredVersesLoadSuccess extends FilteredVersesState {
  final List<Verse> filteredVerses;
  final VisibilityFilter activeFilter;

  const FilteredVersesLoadSuccess(
    this.filteredVerses,
    this.activeFilter,
  );

  @override
  List<Object> get props => [filteredVerses, activeFilter];

  @override
  String toString() {
    return 'FilteredVersesLoadSuccess { filteredVerses: $filteredVerses, activeFilter: $activeFilter }';
  }
}
