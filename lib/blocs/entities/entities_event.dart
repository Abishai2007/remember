import 'package:equatable/equatable.dart';
import 'package:remem_me/models/account.dart';
import 'package:repository_core/repository_core.dart';

abstract class EntitiesEvent<T extends Entity> extends Equatable {
  const EntitiesEvent();

  @override
  List<Object> get props => [];
}


class EntitiesInitiated<T extends Entity> extends EntitiesEvent<T> {
  final Account account;

  EntitiesInitiated({this.account});
}


class EntitiesLoaded<T extends Entity> extends EntitiesEvent<T> {
  final List<T> entities;

  EntitiesLoaded([this.entities = const []]);
}


class EntityAdded<T extends Entity> extends EntitiesEvent<T> {
  final T entity;

  const EntityAdded(this.entity);

  @override
  List<Object> get props => [entity];

  @override
  String toString() => 'EntityAdded { entity: $entity }';
}


class EntitiesAdded<T extends Entity> extends EntitiesEvent<T> {
  final List<T> entities;

  const EntitiesAdded(this.entities);

  @override
  List<Object> get props => [entities];

  @override
  String toString() => 'EntitiesAdded { entity: $entities }';
}


class EntityUpdated<T extends Entity> extends EntitiesEvent<T> {
  final T entity;

  const EntityUpdated(this.entity);

  @override
  List<Object> get props => [entity];

  @override
  String toString() => 'EntityUpdated { updatedEntity: $entity }';
}


class EntitiesUpdated<T extends Entity> extends EntitiesEvent<T> {
  final List<T> entities;

  const EntitiesUpdated(this.entities);

  @override
  List<Object> get props => [entities];

  @override
  String toString() => 'EntitiesUpdated { updatedEntities: ${entities.length} }';
}
