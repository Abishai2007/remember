import 'package:equatable/equatable.dart';

abstract class StatsState extends Equatable {
  const StatsState();

  @override
  List<Object> get props => [];
}

class StatsLoadInProgress extends StatsState {}

class StatsLoadSuccess extends StatsState {
  final int numActive;
  final int numDue;

  const StatsLoadSuccess(this.numActive, this.numDue);

  @override
  List<Object> get props => [numActive, numDue];

  @override
  String toString() {
    return 'StatsLoadSuccess { numActive: $numActive, numDue: $numDue }';
  }
}
