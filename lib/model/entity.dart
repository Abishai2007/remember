import 'package:remem_me/util/id.dart';

import 'serializable.dart';

class Entity implements Serializable {
  Entity({this.id, this.modified, this.deleted});
  int id, modified;
  bool deleted;
  static const String COLUMNS =
      "id INTEGER PRIMARY KEY, "
      "modified INTEGER NOT NULL, "
      "deleted INTEGER NOT NULL, ";

  @override
  Entity.fromDatabaseJson(Map<String, dynamic> data) {
    id = data['id'];
    modified = data['modified'];
    deleted = data['deleted'] != 0;
  }

  @override
  Map<String, dynamic> toDatabaseJson({ int modified }) => {
        "id": id == null ? IdUtil.generate() : id,
        "modified": modified ?? DateTime.now().millisecondsSinceEpoch,
        "deleted": !(deleted ?? false) ? 0 : 1
      };
}
