import 'package:equatable/equatable.dart';
import 'package:repository_core/repository_core.dart';

abstract class EntitiesEvent extends Equatable {
  const EntitiesEvent();

  @override
  List<Object> get props => [];
}

class EntitiesLoaded extends EntitiesEvent {}

class EntityAdded extends EntitiesEvent {
  final Entity entity;

  const EntityAdded(this.entity);

  @override
  List<Object> get props => [entity];

  @override
  String toString() => 'EntityAdded { entity: $entity }';
}

class EntityUpdated extends EntitiesEvent {
  final Entity entity;

  const EntityUpdated(this.entity);

  @override
  List<Object> get props => [entity];

  @override
  String toString() => 'EntityUpdated { updatedEntity: $entity }';
}

class EntityDeleted extends EntitiesEvent {
  final Entity entity;

  const EntityDeleted(this.entity);

  @override
  List<Object> get props => [entity];

  @override
  String toString() => 'EntityDeleted { entity: $entity }';
}
