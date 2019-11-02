//import 'package:flake_uuid/flake_uuid.dart';

import 'entity.dart';

class Label extends Entity {
  String name;
  int collectionId;
  int size;  // transient

  Label({this.name, this.collectionId, id, timestamp, isDeleted}) {
    this.id = id;
    this.timestamp = timestamp;
    this.isDeleted = isDeleted;
  }

  @override
  Label.fromDatabaseJson(Map<String, dynamic> data): super.fromDatabaseJson(data) {
    name = data['name'];
    collectionId = data['collection_id'];
    if(data.containsKey('size')) {
      size = data['size'];
    }
  }

  @override
  Map<String, dynamic> toDatabaseJson({ int timestamp }) =>
      {"name": name, "collection_id": this.collectionId, ...super.toDatabaseJson(timestamp: timestamp)};
}
