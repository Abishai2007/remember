import 'package:equatable/equatable.dart';
import 'package:remem_me/models/models.dart';

abstract class FilteredVersesState {}

class InitialFilterVersesState extends FilteredVersesState {}
class FilterInProgress extends FilteredVersesState {}
class FilterFailure extends FilteredVersesState {}

class FilteredVersesLoadSuccess extends FilteredVersesState {
  final List<Verse>? filteredVerses;
  final VisibilityFilter? activeFilter;
  final bool isUpdating;

  FilteredVersesLoadSuccess({
    this.filteredVerses,
    this.activeFilter,
    this.isUpdating = false,
  });

  @override  // not using Equatable since it seems to have problem with lists
  bool operator ==(o) =>
      o is FilteredVersesLoadSuccess &&
          o.filteredVerses == filteredVerses &&
          o.activeFilter == activeFilter &&
          o.isUpdating == isUpdating;

  @override
  int get hashCode =>
      filteredVerses.hashCode ^
      activeFilter.hashCode ^
      isUpdating.hashCode;

  FilteredVersesLoadSuccess copyWith({
    List<Verse>? filteredVerses,
    VisibilityFilter? activeFilter,
    bool? isUpdating,
  }) =>
      FilteredVersesLoadSuccess(
        filteredVerses: filteredVerses ?? this.filteredVerses,
        activeFilter: activeFilter ?? this.activeFilter,
        isUpdating: isUpdating ?? this.isUpdating,
      );

  @override
  String toString() {
    return 'FilteredVersesLoadSuccess { filteredVerses: '
        '${filteredVerses!.length}, activeFilter: $activeFilter, '
        'isUpdating: $isUpdating }';
  }
}
