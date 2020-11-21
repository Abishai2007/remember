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
  final List<int> ids;

  const SelectionUpdated(this.ids);

  @override
  List<Object> get props => [ids];

  @override
  String toString() => 'SelectionUpdated { ids: $ids }';
}

