import 'package:equatable/equatable.dart';
import 'package:verses_repository_core/src/services/id_generator.dart';

class Verse extends Equatable {
  final int id;
  final String reference;
  final String passage;
  final bool due;

  Verse(
    this.reference, this.passage, {
    this.due = false,
    int id,
  })  : this.id = id ?? IdGenerator().next();

  Verse copyWith({int id, String reference, String passage,  bool due,}) {
    return Verse(
      reference ?? this.reference,
      passage ?? this.passage,
      id: id ?? this.id,
      due: due ?? this.due,
    );
  }

  @override
  List<Object> get props => [due, id, passage, reference];

  @override
  String toString() {
    return 'Verse { due: $due, reference: $reference, passage: $passage, id: $id }';
  }

  Map<String, Object> toJson() {
    return {
      'due': due,
      'reference': reference,
      'passage': passage,
      'id': id,
    };
  }

  static Verse fromJson(Map<String, Object> json) {
    return Verse(
      json['reference'] as String,
      json['passage'] as String,
      id: json['id'] as int,
      due: json['due'] as bool,
    );
  }
}
