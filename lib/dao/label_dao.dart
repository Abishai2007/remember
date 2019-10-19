import 'package:remem_me/model/label.dart';

import 'dao.dart';

class LabelDao extends Dao<Label> {
  static const TABLE = 'label';

  LabelDao() : super(TABLE);

  Label fromDatabaseJson(Map<String, dynamic> data) => Label.fromDatabaseJson(data);

  /// Get all labels of a collection
  Future<List<Label>> getLabels(int collectionId) async {
    final db = await dbProvider.database;

    List<Map<String, dynamic>> result;

      result = await db.query(TABLE,
          where: 'collection_id = ?',
          whereArgs: [collectionId]);

    return result.isEmpty
        ? []
        : result.map((item) => Label.fromDatabaseJson(item)).toList();
  }
}
