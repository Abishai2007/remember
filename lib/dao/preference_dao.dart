import 'package:remem_me/model/entity.dart';
import 'package:remem_me/model/preference.dart';

import 'dao.dart';

class PreferenceDao extends Dao<Preference> {
  PreferenceDao() : super(TABLE);
  static const TABLE = 'preference';
  static const CREATE_TABLE = "CREATE TABLE IF NOT EXISTS ${PreferenceDao.TABLE} ("
      "${Entity.COLUMNS}"
      "key TEXT NOT NULL, "
      "type TEXT NOT NULL, "
      "value TEXT NOT NULL, "
      "parent_id INTEGER, "
      "FOREIGN KEY (parent_id) REFERENCES ${PreferenceDao.TABLE} (id)"
      ");";

  Preference fromDatabaseJson(Map<String, dynamic> data) => Preference.fromDatabaseJson(data);

  /// gets Preference by key
  Future<Preference> getByKey(String key) async {
    final db = await dbProvider.database;
    List<Map<String, dynamic>> result;
    result =
        await db.query(TABLE, where: 'key = ?', whereArgs: [key], limit: 1);
    return result.isNotEmpty ? Preference.fromDatabaseJson(result.first) : null;
  }

  /// gets the children of a Preference
  Future<Preference> getChildren(int id) async {
    final db = await dbProvider.database;
    List<Map<String, dynamic>> result;
    result = await db.query(TABLE, where: 'parent_id = ?', whereArgs: [id]);
    return result.isEmpty
        ? []
        : result.map((item) => Preference.fromDatabaseJson(item));
  }
}
