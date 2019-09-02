import 'package:remem_me/database/database.dart';
import 'package:remem_me/model/preference.dart';
import 'package:remem_me/model/verse.dart';

import 'dao.dart';

class PreferenceDao extends Dao {
  static const TABLE = 'preference';

  PreferenceDao() : super(TABLE);

  /// gets Preference by key
  Future<Preference> getByKey(String key) async {
    final db = await dbProvider.database;
    List<Map<String, dynamic>> result;
    result =
        await db.query(TABLE, where: 'key = ?', whereArgs: [key], limit: 1);
    return result.isNotEmpty ? Preference.fromDatabaseJson(result[0]) : null;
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
