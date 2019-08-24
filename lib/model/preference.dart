import 'entity.dart';
import 'user.dart';

class Preference extends Entity {
  static const String STRING = 'String';
  static const String INT = 'int';
  static const String DOUBLE = 'double';
  static const String BOOL = 'bool';
  String key;
  String type;
  String value;
  User user;

  Preference(
      {this.key, this.type, this.value, this.user, id, timestamp, isDeleted}) {
    this.id = id;
    this.timestamp = timestamp;
    this.isDeleted = isDeleted;
  }

  @override
  Preference.fromDatabaseJson(Map<String, dynamic> data)
      : super.fromDatabaseJson(data) {
    key = data['key'];
    type = data['type'];
    value = data['value'];
    user = data['user_id'];
  }

  @override
  Map<String, dynamic> toDatabaseJson() => {
        "key": key,
        "type": type,
        "value": value,
        "user": user.id,
        ...super.toDatabaseJson()
      };
}
