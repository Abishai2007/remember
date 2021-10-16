import 'entity.dart';

class TagEntity extends Entity {
  final String text;
  final bool? included;
  final String? accountId;
  final bool? published; // read only

  TagEntity(this.text,
      {this.included, this.accountId, this.published = false, String? id, int? modified, bool? deleted,})
      : super(id: id, modified: modified, deleted: deleted);

  TagEntity copyWith({
    String? text,
    bool? included,
    String? accountId,
    bool? published,
    String? id,
    int? modified,
    bool? deleted,
    List<String> nullValues = const [],
  }) {
    return TagEntity(text ?? this.text,
        included: included ??
            (nullValues.contains('included') ? null : this.included),
        accountId: accountId ?? this.accountId,
        published: published ?? this.published,
        id: id ?? this.id,
        modified: modified ?? this.modified,
        deleted: deleted ?? this.deleted);
  }

  @override
  List<Object?> get props => super.props + [text, included, accountId, published];

  @override
  String toString() {
    return 'Tag {  text: $text,  included: $included, account: $accountId, '
        'published: $published, '
        'id: $id, modified: $modified, deleted: $deleted }';
  }

  Map<String, Object?> toJson() {
    final map = super.toJson();
    map.addAll({
      'text': text,
      'included': included,
      'account': accountId,
    });
    return map;
  }

  static TagEntity fromJson(Map<String, dynamic> json) {
    return TagEntity(
      json['text'] as String,
      included: json['included'] as bool?,
      accountId: json['account'] as String?,
      published: json['published'] as bool?,
      id: json['id'] as String?,
      modified: json['modified'] as int?,
      deleted: json['deleted'] as bool?,
    );
  }

  @override
  String? get label {
    return text;
  }
}
