import 'package:equatable/equatable.dart';
import 'package:remem_me/models/models.dart';
import 'package:repository_core/repository_core.dart';


abstract class SelectionEvent extends Equatable {
  const SelectionEvent();
}

class BoxUpdated extends SelectionEvent {
  final Box box;

  const BoxUpdated(this.box);

  @override
  List<Object> get props => [box];

  @override
  String toString() => 'BoxUpdated { tab: $box }';
}


class SelectionUpdated extends SelectionEvent {
  final Map<int, Verse> verses;

  const SelectionUpdated(this.verses);

  @override
  List<Object> get props => [verses];

  @override
  String toString() => 'SelectionUpdated { ids: ${verses.keys} }';
}


class TagsChanged extends SelectionEvent {
  final Map<TagEntity, bool> tagSelection;

  const TagsChanged(this.tagSelection);

  @override
  List<Object> get props => [tagSelection];

  @override
  String toString() => 'TagsChanged { tagSelection: ${tagSelection.values.where((value) => value != null)} changed }';
}


/*class SelectionEntryUpdated extends SelectionEvent {
  final Verse verse;

  const SelectionEntryUpdated(this.verse);

  @override
  List<Object> get props => [verse];

  @override
  String toString() => 'SelectionEntryUpdated { verse: $verse }';
}*/

