import 'package:repository_core/repository_core.dart';

class Tag extends TagEntity {
  final int size;

  Tag(
    text, {
    included = true,
    int account,
    int id,
    int modified,
    bool deleted,
    this.size, // transient
  }) : super(text, included: included, id: id, modified: modified, deleted: deleted);

  Tag.fromEntity(TagEntity entity, {this.size})
      : super(entity.text, included: entity.included, id: entity.id);

  Tag copyWith({
    String text,
    bool included,
    int account,
    int id,
    int modified,
    bool deleted,
    int size,
    List<String> nullValues = const [],
  }) {
    return Tag(text ?? this.text,
        included: included ??
            (nullValues.contains('included') ? null : this.included),
        account: account ?? this.account,
        size: size ?? (nullValues.contains('size') ? null : this.size),
        id: id ?? this.id,
        modified: modified ?? this.modified,
        deleted: deleted ?? this.deleted);
  }
}
