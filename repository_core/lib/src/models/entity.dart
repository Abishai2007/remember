import 'package:equatable/equatable.dart';
import 'package:repository_core/src/services/id_generator.dart';

class Entity extends Equatable {
  final int id;

  Entity(
     {
    int id,
  }) : this.id = id ?? IdGenerator().next();

  Entity copyWith({
    String text,
    int id,
  }) {
    return Entity(
      id: id ?? this.id,
    );
  }

  @override
  List<Object> get props => [id];

  @override
  String toString() {
    return 'Entity { id: $id }';
  }

  Map<String, Object> toJson() {
    return {
      'id': id,
    };
  }

  static Entity fromJson(Map<String, Object> json) {
    return Entity(
      id: json['id'] as int,
    );
  }
}
