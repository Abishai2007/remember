
import 'entity.dart';

class TagEntity extends Entity {
  final String text;
  final bool included;

  TagEntity(
    this.text, { this.included = true,
    int id,
  }) : super(id: id);

  TagEntity copyWith({
    String text,
    bool included,
    int id,
    List<String> nullValues = const [],
  }) {
    return TagEntity(
      text ?? this.text,
      included: included ?? (nullValues.contains('included') ? null : this.included),
      id: id ?? this.id,
    );
  }

  @override
  List<Object> get props => super.props + [text, included];

  @override
  String toString() {
    return 'Tag {  text: $text,  included: $included, id: $id }';
  }

  Map<String, Object> toJson() {
    final map = super.toJson();
    map.addAll({
      'text': text,
      'included': included,
    });
    return map;
  }

  static TagEntity fromJson(Map<String, Object> json) {
    return TagEntity(
      json['text'] as String,
      included: true, // json['included'] as bool,
      id: json['id'] as int,
    );
  }
}
