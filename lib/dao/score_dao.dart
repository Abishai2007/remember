import 'package:remem_me/dao/collection_dao.dart';
import 'package:remem_me/database/database.dart';
import 'package:remem_me/model/score.dart';

/// Data Access Object
/// manages all local database Create Read Update Delete (CRUD) operations
class ScoreDao {
  final dbProvider = DatabaseProvider.dbProvider;
  static const TABLE = 'score';
  static const CREATE_TABLE = "CREATE TABLE IF NOT EXISTS ${ScoreDao.TABLE} ("
      "collection_id INTEGER NOT NULL, "
      "day INTEGER NOT NULL, "
      "sum INTEGER NOT NULL, "
      "timestamp INTEGER NOT NULL, "
      "FOREIGN KEY (collection_id) REFERENCES ${CollectionDao.TABLE} (id), "
      "PRIMARY KEY (collection_id, day)"
      ") WITHOUT ROWID;";

  Score fromDatabaseJson(Map<String, dynamic> data) => Score.fromDatabaseJson(data);


  /// Gets all items
  Future<List<Score>> all() async {
    final db = await dbProvider.database;
    List<Map<String, dynamic>> result;
    result = await db.query(TABLE);
    return result.isEmpty
        ? []
        : result.map((item) => fromDatabaseJson(item)).toList();
  }

  /// Get all scores of a collection
  Future<List<Score>> getScores(int collectionId) async {
    final db = await dbProvider.database;
    List<Map<String, dynamic>> result;
    result = await db
        .query(TABLE, where: 'collection_id = ?', whereArgs: [collectionId]);
    return result.isEmpty
        ? []
        : result.map((item) => Score.fromDatabaseJson(item)).toList();
  }

  /// Tests if table is empty
  Future<bool> isEmpty() async {
    final db = await dbProvider.database;
    List<Map<String, dynamic>> result;
    result = await db.query(TABLE, limit: 1);
    return result.isEmpty;
  }

  /// Adds new record
  Future<int> create(Score instance) async {
    final db = await dbProvider.database;
    var result = await db.insert(TABLE, instance.toDatabaseJson());
    return result;
  }

  /// Reads existing record
  Future<Score> read(int collectionId, int day) async {
    final db = await dbProvider.database;
    var result = await db.query(TABLE, where: 'collection_id = ? AND day = ?', whereArgs: [collectionId, day],  limit: 1);
    return result.isNotEmpty ? fromDatabaseJson(result.first) : null;
  }

  /// Updates  record
  Future<int> update(Score instance) async {
    final db = await dbProvider.database;
    var result = await db.update(TABLE, instance.toDatabaseJson(),
        where: 'collection_id = ? AND day = ?', whereArgs: [instance.collectionId, instance.day]);
    return result;
  }

  /// Deletes record
  Future<int> delete(int collectionId, int day) async {
    final db = await dbProvider.database;
    var result = await db.delete(TABLE, where: 'collection_id = ? AND day = ?', whereArgs: [collectionId, day]);
    return result;
  }

  /// Deletes table
  Future<int> deleteAll() async {
    final db = await dbProvider.database;
    var result = await db.delete(
      TABLE,
    );
    return result;
  }
}
