import 'package:equatable/equatable.dart';
import 'package:verses_repository_core/verses_repository_core.dart';

abstract class ScoresEvent extends Equatable {
  const ScoresEvent();
}

class ScoresUpdated extends ScoresEvent {
  final List<Verse> verses;

  const ScoresUpdated(this.verses);

  @override
  List<Object> get props => [verses];

  @override
  String toString() => 'UpdateScores { verses: $verses }';
}
