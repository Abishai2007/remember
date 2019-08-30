//import 'package:flake_uuid/flake_uuid.dart';
import 'serializable.dart';

class User implements Serializable {
  int id;
  String token;
  int lastSync;

  User({this.id, this.token, this.lastSync});

  @override
  User.fromDatabaseJson(Map<String, dynamic> data) {
    id = data['id'];
    token = data['token'];
    lastSync = data['last_sync'];
  }

  @override
  Map<String, dynamic> toDatabaseJson() =>
      {"id": id, "token": token, "lastSync": lastSync};
}
