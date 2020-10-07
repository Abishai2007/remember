import 'package:equatable/equatable.dart';
import 'package:remem_me/models/models.dart';
import 'package:verses_repository_core/verses_repository_core.dart';


abstract class FilteredVersesState extends Equatable {
  const FilteredVersesState();

  @override
  List<Object> get props => [];
}

class FilteredVersesLoadInProgress extends FilteredVersesState {}

class FilteredVersesLoadSuccess extends FilteredVersesState {
  final List<Verse> filteredVerses;
  final List<Verse> newVerses;
  final List<Verse> dueVerses;
  final List<Verse> knownVerses;
  final VisibilityFilter activeFilter;

  const FilteredVersesLoadSuccess({
    this.filteredVerses,
    this.newVerses,
    this.dueVerses,
    this.knownVerses,
    this.activeFilter,
  });

  @override
  List<Object> get props => [filteredVerses, activeFilter];

  @override
  String toString() {
    return 'FilteredVersesLoadSuccess { filteredVerses: $filteredVerses, activeFilter: $activeFilter }';
  }
}
