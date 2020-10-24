
import 'entity.dart';

class Tag extends Entity {
  final String text;

  Tag(
    this.text, {
    int id,
  }) : super(id: id);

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
  List<Object> get props => super.props + [text];

  @override
  String toString() {
    return 'Tag {  text: $text, id: $id }';
  }

  Map<String, Object> toJson() {
    final map = super.toJson();
    map.addAll({
      'text': text,
    });
    return map;
  }

  static Tag fromJson(Map<String, Object> json) {
    return Tag(
      json['text'] as String,
      id: json['id'] as int,
    );
  }
}
