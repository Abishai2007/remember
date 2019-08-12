abstract class Serializable {
  Serializable.fromDatabaseJson(Map<String, dynamic> data);
  Map<String, dynamic> toDatabaseJson();
}