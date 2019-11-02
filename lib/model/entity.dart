import 'package:flake_uuid/flake_uuid.dart';
import 'serializable.dart';

class Entity implements Serializable {
  Entity({this.id, this.timestamp, this.isDeleted});
  int id, timestamp;
  bool isDeleted;
  static const String COLUMNS =
      "id INTEGER PRIMARY KEY, "
      "timestamp INTEGER NOT NULL, "
      "is_deleted INTEGER NOT NULL, ";

  @override
  Entity.fromDatabaseJson(Map<String, dynamic> data) {
    id = data['id'];
    timestamp = data['timestamp'];
    isDeleted = data['is_deleted'] != 0;
  }

  @override
  Map<String, dynamic> toDatabaseJson({ int timestamp }) => {
        "id": id == null ? flake64.nextInt() : id,
        "timestamp": timestamp ?? DateTime.now().millisecondsSinceEpoch,
        "is_deleted": !(isDeleted ?? false) ? 0 : 1
      };
}
