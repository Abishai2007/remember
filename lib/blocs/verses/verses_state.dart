import 'package:equatable/equatable.dart';
import 'package:verses_repository_core/verses_repository_core.dart';

abstract class VersesState extends Equatable {
  const VersesState();

  @override
  List<Object> get props => [];
}

class VersesLoadInProgress extends VersesState {}

class VersesLoadSuccess extends VersesState {
  final List<Verse> verses;

  const VersesLoadSuccess([this.verses = const []]);

  @override
  List<Object> get props => [verses];

  @override
  String toString() => 'VersesLoadSuccess { verses: $verses }';
}

class VersesLoadFailure extends VersesState {}
