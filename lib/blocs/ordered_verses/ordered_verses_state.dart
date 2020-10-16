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
  final List<int> selection;

  const OrderSuccess(this.order, this.verses, {this.selection = const []});


  @override
  List<Object> get props => [order, verses, selection];


  OrderSuccess copyWith({
    VerseOrder order,
    List<Verse> verses,
    List<int> selection,
  }) {
    return OrderSuccess(
      order ?? this.order,
      verses ?? this.verses,
      selection: selection ?? this.selection,
    );
  }


  @override
  String toString() {
    return 'OrderedVersesLoadSuccess { order: $order, verses: $verses, selection: $selection }';
  }
}
