import 'entity.dart';
import 'user.dart';

class Preference extends Entity {
  static const String STRING = 'String';
  static const String INT = 'int';
  static const String DOUBLE = 'double';
  static const String BOOL = 'bool';
  static const String GROUP = 'GROUP';
  String key;
  String type;
  String value;
  User user;
  Preference parent;

  Preference(
      {this.key, this.type, this.value, this.user, id, timestamp, isDeleted}) {
    this.id = id;
    this.timestamp = timestamp;
    this.isDeleted = isDeleted;
  }

  List<Preference> children() {
    // todo: implement this
    return [];
  }

  @override
  Preference.fromDatabaseJson(Map<String, dynamic> data)
      : super.fromDatabaseJson(data) {
    key = data['key'];
    type = data['type'];
    value = data['value'];
    user = data['user_id'];
    parent = data['parent_id'];
  }

  @override
  Map<String, dynamic> toDatabaseJson() => {
        "key": key,
        "type": type,
        "value": value,
        "user_id": user?.id,
        "parent_id": parent?.id,
        ...super.toDatabaseJson()
      };
}
