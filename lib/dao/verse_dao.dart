import 'package:remem_me/model/entity.dart';
import 'package:remem_me/model/verse.dart';

import 'collection_dao.dart';
import 'dao.dart';

class VerseDao extends Dao<Verse> {
  VerseDao() : super(TABLE);
  static const TABLE = 'verse';
  static const CREATE_TABLE = "CREATE TABLE IF NOT EXISTS ${VerseDao.TABLE} ("
      "${Entity.COLUMNS}"
      "reference TEXT NOT NULL, "
      "source TEXT, "
      "topic TEXT, "
      "image TEXT, "
      "passage TEXT NOT NULL, "
      "committed_on INTEGER, "
      "reviewed_on INTEGER, "
      "due_on INTEGER, "
      "level INTEGER, "
      "collection_id INTEGER NOT NULL, "
      "FOREIGN KEY (collection_id) REFERENCES ${CollectionDao.TABLE} (id)"
      ");";

  Verse fromDatabaseJson(Map<String, dynamic> data) =>
      Verse.fromDatabaseJson(data);


  /// Gets All Verse items
  /// Searches if query string was passed
  Future<List<Verse>> getVerses(int collectionId,
      {List<String> columns, String query}) async {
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

  Future<Map<int, int>> countByCollection() async {
    final db = await dbProvider.database;
    List<Map<String, dynamic>> result;
    result = await db.query(TABLE,
      columns: ['collection_id', 'COUNT(id) as size'],
      groupBy: 'collection_id');
    final map = Map<int, int>();
    result.forEach((row) => map[row['collection_id']] = row['size']);
    return map;
  }
}
