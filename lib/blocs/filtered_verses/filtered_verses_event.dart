import 'package:equatable/equatable.dart';
import 'package:remem_me/models/models.dart';
import 'package:repository_core/repository_core.dart';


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

class TagsUpdated extends FilteredVersesEvent {
  final List<Tag> tags;

  const TagsUpdated(this.tags);

  @override
  List<Object> get props => [tags];

  @override
  String toString() => 'TagsUpdated { verses: $tags }';
}
