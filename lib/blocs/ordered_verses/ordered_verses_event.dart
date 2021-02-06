import 'package:equatable/equatable.dart';
import 'package:remem_me/models/models.dart';
import 'package:repository_core/repository_core.dart';


abstract class OrderedVersesEvent extends Equatable {
  const OrderedVersesEvent();
}


class OrderUpdated extends OrderedVersesEvent {
  final VerseOrder order;

  const OrderUpdated(this.order);

  @override
  List<Object> get props => [order];

  @override
  String toString() => 'OrderUpdated { order: $order }';
}


class FilteredVersesUpdated extends OrderedVersesEvent {
  final List<Verse> verses;

  const FilteredVersesUpdated(this.verses);

  @override
  List<Object> get props => [verses];

  @override
  String toString() => 'VersesUpdated { verses: ${verses.length} }';
}
