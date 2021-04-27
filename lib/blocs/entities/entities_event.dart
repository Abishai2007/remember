import 'package:equatable/equatable.dart';
import 'package:remem_me/models/account.dart';
import 'package:repository_core/repository_core.dart';

abstract class EntitiesEvent<T extends Entity> extends Equatable {
  const EntitiesEvent();

  @override
  List<Object> get props => [];
}


class EntitiesLoaded<T extends Entity> extends EntitiesEvent<T> {
  final Account account;

  EntitiesLoaded({this.account});
}


//class EntitiesLoaded<T extends Entity> extends EntitiesEvent<T> {
 // final List<T> entities;
//
//  EntitiesLoaded([this.entities = const []]);
//}


class EntitiesAdded<T extends Entity> extends EntitiesEvent<T> {
  final List<T> entities;
  final bool persist;

  const EntitiesAdded(this.entities, {this.persist = true});

  @override
  List<Object> get props => [entities];

  @override
  String toString() => 'EntitiesAdded { entity: $entities, persist: $persist }';
}


class EntitiesUpdated<T extends Entity> extends EntitiesEvent<T> {
  final List<T> entities;
  final bool persist;

  const EntitiesUpdated(this.entities, {this.persist = true});

  @override
  List<Object> get props => [entities];

  @override
  String toString() => 'EntitiesUpdated { updatedEntities: ${entities.length}, persist: $persist }';
}
