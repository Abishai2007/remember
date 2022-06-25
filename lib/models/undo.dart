import 'package:equatable/equatable.dart';

enum EntityAction { create, update, delete }

class Undo extends Equatable {
  final Type type;
  final EntityAction action;
  final List entities;

  Undo(this.action, {this.entities = const []})
      : type = entities.first.runtimeType;

  @override
  List<Object?> get props => [action, entities];

  @override
  String toString() => 'Undone { undo: $action, '
      'entities: ${entities.length} }';
}
