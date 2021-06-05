import 'package:equatable/equatable.dart';
import 'package:remem_me/models/verse.dart';

abstract class StudyEvent extends Equatable {
  const StudyEvent();

  @override
  List<Object> get props => [];
}

class StudyStarted extends StudyEvent {
  final Verse verse;

  const StudyStarted([this.verse]);

  @override
  List<Object> get props => [verse];

  @override
  String toString() => 'StudyStarted { verse: $verse }';
}


class Obfuscated extends StudyEvent {}


class Revealed extends StudyEvent {
  final int i;
  final int j;

  const Revealed(this.i, this.j);

  @override
  List<Object> get props => [i, j];

  @override
  String toString() => 'Revealed { i: $i, j: $j }';
}


class Puzzled extends StudyEvent {}
