import 'package:equatable/equatable.dart';
import 'package:remem_me/models/models.dart';

abstract class StatsEvent extends Equatable {
  const StatsEvent();
}

class StatsUpdated extends StatsEvent {
  final List<Verse> verses;

  const StatsUpdated(this.verses);

  @override
  List<Object> get props => [verses];

  @override
  String toString() => 'UpdateStats { verses: $verses }';
}
