import 'package:equatable/equatable.dart';
import 'package:remem_me/models/models.dart';

abstract class OrderedVersesState extends Equatable {
  const OrderedVersesState();

  @override
  List<Object> get props => [];
}

class OrderInProgress extends OrderedVersesState {}
class OrderFailure extends OrderedVersesState {}

class OrderSuccess extends OrderedVersesState {
  final VerseOrder order;
  final List<Verse> verses;

  const OrderSuccess(this.order, this.verses,);

  @override
  List<Object> get props => [order, verses,];

  @override
  String toString() {
    return 'OrderSuccess { order: $order, verses: ${verses.length} }';
  }
}
