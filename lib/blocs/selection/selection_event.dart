import 'package:equatable/equatable.dart';
import 'package:remem_me/models/models.dart';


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


class SelectionEntryUpdated extends SelectionEvent {
  final Verse verse;

  const SelectionEntryUpdated(this.verse);

  @override
  List<Object> get props => [verse];

  @override
  String toString() => 'SelectionEntryUpdated { verse: $verse }';
}

