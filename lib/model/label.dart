//import 'package:flake_uuid/flake_uuid.dart';

import 'entity.dart';

class Label extends Entity {
  String name;
  int collectionId;

  Label({this.name, this.collectionId, id, timestamp, isDeleted}) {
    this.id = id;
    this.timestamp = timestamp;
    this.isDeleted = isDeleted;
  }

  @override
  Label.fromDatabaseJson(Map<String, dynamic> data): super.fromDatabaseJson(data) {
    name = data['name'];
    collectionId = data['collection_id'];
  }

  @override
  Map<String, dynamic> toDatabaseJson() =>
      {"name": name, "collection_id": this.collectionId, ...super.toDatabaseJson()};
}
