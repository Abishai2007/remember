import 'package:equatable/equatable.dart';
import 'package:repository_core/src/services/id_generator.dart';

class Tag extends Equatable {
  final String text;
  final int id;

  Tag(
    this.text, {
    int id,
  }) : this.id = id ?? IdGenerator().next();

  Tag copyWith({
    String text,
    int id,
  }) {
    return Tag(
      text ?? this.text,
      id: id ?? this.id,
    );
  }

  @override
  List<Object> get props => [id, text];

  @override
  String toString() {
    return 'Tag {  text: $text, id: $id }';
  }

  Map<String, Object> toJson() {
    return {
      'text': text,
      'id': id,
    };
  }

  static Tag fromJson(Map<String, Object> json) {
    return Tag(
      json['text'] as String,
      id: json['id'] as int,
    );
  }
}
