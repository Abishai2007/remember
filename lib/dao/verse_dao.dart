import 'package:remem_me/model/verse.dart';

import 'dao.dart';

class VerseDao extends Dao<Verse> {
  static const TABLE = 'verse';

  VerseDao() : super(TABLE);

  Verse fromDatabaseJson(Map<String, dynamic> data) => Verse.fromDatabaseJson(data);


  /// Gets All Verse items
  /// Searches if query string was passed
  Future<List<Verse>> getVerses(int collectionId, {List<String> columns, String query}) async {
    final db = await dbProvider.database;

    List<Map<String, dynamic>> result;
    if (query != null) {
      if (query.isNotEmpty)
        result = await db.query(TABLE, columns: columns,
            where: 'passage LIKE ? AND collection_id = ?',
            whereArgs: ["%$query%", collectionId]);
    } else {
      result = await db.query(TABLE, columns: columns,
          where: 'collection_id = ?',
          whereArgs: [collectionId]);
    }

    return result.isEmpty
        ? []
        : result.map((item) => Verse.fromDatabaseJson(item)).toList();
  }
}
