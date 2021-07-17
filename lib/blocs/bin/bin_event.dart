import 'package:equatable/equatable.dart';
import 'package:remem_me/models/account.dart';
import 'package:repository_core/repository_core.dart';

abstract class BinEvent extends Equatable {
  const BinEvent();

  @override
  List<Object> get props => [];
}


class BinLoaded extends BinEvent {
  final Account account;

  BinLoaded({this.account});
}


class Shredded extends BinEvent {
  final List<Entity> entities;

  const Shredded(this.entities);

  @override
  List<Object> get props => [entities];

  @override
  String toString() => 'Shredded { entities: ${entities.length} }';
}


class Restored extends BinEvent {
  final List<Entity> entities;

  const Restored(this.entities);

  @override
  List<Object> get props => [entities];

  @override
  String toString() => 'Restored { entities: ${entities.length} }';
}

class AllWasteSelected extends BinEvent {}
class NoWasteSelected extends BinEvent {}

class WasteSelected extends BinEvent {
  final Entity entity;

  const WasteSelected(this.entity);

  @override
  List<Object> get props => [entity];

  @override
  String toString() => 'WasteSelected { entity: $entity }';
}
