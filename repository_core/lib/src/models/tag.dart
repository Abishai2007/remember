import 'entity.dart';

class TagEntity extends Entity {
  final String text;
  final bool included;
  final int account;

  TagEntity(
    this.text, {
    this.included = true,
    this.account,
    int id,
  }) : super(id: id);

  TagEntity copyWith({
    String text,
    bool included,
    int account,
    int id,
    List<String> nullValues = const [],
  }) {
    return TagEntity(
      text ?? this.text,
      included:
          included ?? (nullValues.contains('included') ? null : this.included),
      account: account ?? this.account,
      id: id ?? this.id,
    );
  }

  @override
  List<Object> get props => super.props + [text, included, account];

  @override
  String toString() {
    return 'Tag {  text: $text,  included: $included, account: $account, id: $id }';
  }

  Map<String, Object> toJson() {
    final map = super.toJson();
    map.addAll({
      'text': text,
      'included': included,
      'account': account,
    });
    return map;
  }

  static TagEntity fromJson(Map<String, Object> json) {
    return TagEntity(
      json['text'] as String,
      included: true, // json['included'] as bool,
      account: json['account'],
      id: json['id'] as int,
    );
  }
}
