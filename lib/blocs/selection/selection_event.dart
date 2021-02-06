import 'package:equatable/equatable.dart';
import 'package:remem_me/models/models.dart';
import 'package:repository_core/repository_core.dart';


abstract class SelectionEvent extends Equatable {
  const SelectionEvent();

  @override
  List<Object> get props => [];
}

class SearchActivated extends SelectionEvent {}
class SearchDeactivated extends SelectionEvent {}

class BoxUpdated extends SelectionEvent {
  final Box box;

  const BoxUpdated(this.box);

  @override
  List<Object> get props => [box];

  @override
  String toString() => 'BoxUpdated { tab: $box }';
}


class SelectionUpdated extends SelectionEvent {
  final Map<int, Verse> selection;

  const SelectionUpdated(this.selection);

  @override
  List<Object> get props => [selection];

  @override
  String toString() => 'SelectionUpdated { ids: ${selection.keys} }';
}


class TagsChanged extends SelectionEvent {
  final Map<TagEntity, bool> tagSelection;

  const TagsChanged(this.tagSelection);

  @override
  List<Object> get props => [tagSelection];

  @override
  String toString() => 'TagsChanged { tagSelection: ${tagSelection.values.where((value) => value != null)} changed }';
}

