import 'package:equatable/equatable.dart';
import 'package:remem_me/models/models.dart';
import 'package:repository_core/repository_core.dart';


abstract class OrderedVersesState extends Equatable {
  const OrderedVersesState();

  @override
  List<Object> get props => [];
}

class OrderInProgress extends OrderedVersesState {}

class OrderSuccess extends OrderedVersesState {
  final VerseOrder order;
  final List<Verse> verses;

  const OrderSuccess(this.order, this.verses);


  @override
  List<Object> get props => [order, verses];


  @override
  String toString() {
    return 'OrderedVersesLoadSuccess { order: $order, verses: $verses }';
  }
}
