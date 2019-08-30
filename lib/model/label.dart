//import 'package:flake_uuid/flake_uuid.dart';

import 'entity.dart';

class Label extends Entity {
  String name;

  Label({this.name, id, timestamp, isDeleted}) {
    this.id = id;
    this.timestamp = timestamp;
    this.isDeleted = isDeleted;
  }

  @override
  Label.fromDatabaseJson(Map<String, dynamic> data): super.fromDatabaseJson(data) {
    name = data['name'];
  }

  @override
  Map<String, dynamic> toDatabaseJson() =>
      {"name": name, ...super.toDatabaseJson()};
}
