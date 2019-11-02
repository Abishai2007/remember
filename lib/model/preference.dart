import 'entity.dart';

class Preference extends Entity {
  static const String STRING = 'String';
  static const String INT = 'int';
  static const String DOUBLE = 'double';
  static const String BOOL = 'bool';
  static const String GROUP = 'GROUP';
  static const String HIDDEN = 'HIDDEN';  // don't sync
  String key;
  String type;
  String value;
  Preference parent;

  /// Preferences are app/user scoped
  /// For collection scope (e.g. Bible language) add a collection property
  Preference(
      {this.key, this.type, this.value, id, timestamp, isDeleted}) {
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
    parent = data['parent_id'];
  }

  @override
  Map<String, dynamic> toDatabaseJson({ int timestamp }) => {
        "key": key,
        "type": type,
        "value": value,
        "parent_id": parent?.id,
        ...super.toDatabaseJson(timestamp: timestamp)
      };
}
