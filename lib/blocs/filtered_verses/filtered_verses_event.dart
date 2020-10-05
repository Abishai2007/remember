import 'package:equatable/equatable.dart';
import 'package:flutter_verses/models/models.dart';

abstract class FilteredVersesEvent extends Equatable {
  const FilteredVersesEvent();
}

class FilterUpdated extends FilteredVersesEvent {
  final VisibilityFilter filter;

  const FilterUpdated(this.filter);

  @override
  List<Object> get props => [filter];

  @override
  String toString() => 'FilterUpdated { filter: $filter }';
}

class VersesUpdated extends FilteredVersesEvent {
  final List<Verse> verses;

  const VersesUpdated(this.verses);

  @override
  List<Object> get props => [verses];

  @override
  String toString() => 'VersesUpdated { verses: $verses }';
}
