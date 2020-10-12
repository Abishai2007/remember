import 'package:equatable/equatable.dart';
import 'package:repository_core/repository_core.dart';

abstract class EntitiesState extends Equatable {
  const EntitiesState();

  @override
  List<Object> get props => [];
}

class EntitiesLoadInProgress extends EntitiesState {}

class EntitiesLoadSuccess extends EntitiesState {
  final List<Entity> entities;

  const EntitiesLoadSuccess([this.entities = const []]);

  @override
  List<Object> get props => [entities];

  @override
  String toString() => 'EntitiesLoadSuccess { entities: $entities }';
}

class EntitiesLoadFailure extends EntitiesState {}
