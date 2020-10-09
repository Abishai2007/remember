import 'package:equatable/equatable.dart';
import 'package:verses_repository_core/src/services/id_generator.dart';

class Verse extends Equatable {
  final String reference;
  final String passage;
  final bool due;
  final int id;

  Verse(
    this.reference,
    this.passage, {
    this.due = false,
    int id,
  }) : this.id = id ?? IdGenerator().next();

  Verse copyWith({
    String reference,
    String passage,
    bool due,
    int id,
  }) {
    return Verse(
      reference ?? this.reference,
      passage ?? this.passage,
      due: due ?? this.due,
      id: id ?? this.id,
    );
  }

  @override
  List<Object> get props => [due, id, passage, reference];

  @override
  String toString() {
    return 'Verse {  reference: $reference, '
        'passage: ${passage.length > 10 ? passage.replaceRange(10, passage.length, '…') : passage}, '
        'due: $due, id: $id }';
  }

  Map<String, Object> toJson() {
    return {
      'reference': reference,
      'passage': passage,
      'due': due,
      'id': id,
    };
  }

  static Verse fromJson(Map<String, Object> json) {
    return Verse(
      json['reference'] as String,
      json['passage'] as String,
      due: json['due'] as bool,
      id: json['id'] as int,
    );
  }
}
