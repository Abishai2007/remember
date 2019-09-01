import 'package:remem_me/database/database.dart';
import 'package:remem_me/model/entity.dart';

/// Data Access Object
/// manages all local database Create Read Update Delete (CRUD) operations
class Dao<T extends Entity> {
  Dao(this.table);
  final dbProvider = DatabaseProvider.dbProvider;
  final String table;

  /// Adds new record
  Future<int> create(T instance) async {
    final db = await dbProvider.database;
    var result = db.insert(table, instance.toDatabaseJson());
    return result;
  }

  /// Updates  record
  Future<int> update(T instance) async {
    final db = await dbProvider.database;

    var result = await db.update(table, instance.toDatabaseJson(),
        where: "id = ?", whereArgs: [instance.id]);

    return result;
  }

  /// Deletes record
  Future<int> delete(int id) async {
    final db = await dbProvider.database;
    var result = await db.delete(table, where: 'id = ?', whereArgs: [id]);
    return result;
  }

  /// Deletes table
  Future deleteAll() async {
    final db = await dbProvider.database;
    var result = await db.delete(
      table,
    );

    return result;
  }
}