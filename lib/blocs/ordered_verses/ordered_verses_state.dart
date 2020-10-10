import 'package:equatable/equatable.dart';
import 'package:remem_me/models/models.dart';
import 'package:verses_repository_core/verses_repository_core.dart';


abstract class OrderedVersesState extends Equatable {
  const OrderedVersesState();

  @override
  List<Object> get props => [];
}

class OrderInProgress extends OrderedVersesState {}

class OrderSuccess extends OrderedVersesState {
  final VerseOrder order;
  final List<Verse> box;

  const OrderSuccess(this.order, this.box);


  @override
  List<Object> get props => [order, box];


  @override
  String toString() {
    return 'OrderedVersesLoadSuccess { orders: $order, boxes: $box }';
  }
}
