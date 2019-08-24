import 'package:flake_uuid/flake_uuid.dart';
import 'serializable.dart';

class Entity implements Serializable {
  int id, timestamp;
  bool isDeleted;

  Entity({this.id, this.timestamp, this.isDeleted});

  @override
  Entity.fromDatabaseJson(Map<String, dynamic> data) {
    id = data['id'];
    timestamp = data['timestamp'];
    isDeleted = data['is_deleted'] != 0;
  }

  @override
  Map<String, dynamic> toDatabaseJson() => {
        "id": id == null ? flake64.nextInt() : id,
        "timestamp": DateTime.now().millisecondsSinceEpoch,
        "is_deleted": !(isDeleted ?? false) ? 0 : 1
      };
}
