import 'entity.dart';
import 'user.dart';

class Preference extends Entity {
  static final String STRING = 'String';
  static final String INT = 'int';
  static final String DOUBLE = 'double';
  static final String BOOL = 'bool';
  String key;
  String type;
  String value;
  User user;

  //When using curly braces { } we note dart that
  //the parameters are optional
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
