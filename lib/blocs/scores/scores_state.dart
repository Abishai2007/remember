import 'package:equatable/equatable.dart';

abstract class ScoresState extends Equatable {
  const ScoresState();

  @override
  List<Object> get props => [];
}

class ScoresLoadInProgress extends ScoresState {}

class ScoresLoadSuccess extends ScoresState {
  final int numActive;
  final int numDue;

  const ScoresLoadSuccess(this.numActive, this.numDue);

  @override
  List<Object> get props => [numActive, numDue];

  @override
  String toString() {
    return 'ScoresLoadSuccess { numActive: $numActive, numDue: $numDue }';
  }
}
