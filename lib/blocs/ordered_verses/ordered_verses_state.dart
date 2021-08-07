import 'package:equatable/equatable.dart';
import 'package:remem_me/models/models.dart';
import 'package:repository_core/repository_core.dart';

abstract class OrderedVersesState extends Equatable {
  const OrderedVersesState();

  @override
  List<Object> get props => [];
}

class InitialOrderedVersesState extends OrderedVersesState {}
class OrderInProgress extends OrderedVersesState {}
class OrderFailure extends OrderedVersesState {}

class OrderSuccess extends OrderedVersesState {
  final List<Verse> verses;
  final bool isUpdating;

  const OrderSuccess(this.verses, {this.isUpdating = false});

  @override
  List<Object> get props => [verses, isUpdating];

  OrderSuccess copyWith({
    bool isUpdating,
  }) =>
      OrderSuccess(this.verses,
          isUpdating: isUpdating ?? this.isUpdating);

  @override
  String toString() {
    return 'OrderSuccess { verses: ${verses.length}, isUpdating: $isUpdating }';
  }
}
