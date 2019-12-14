import 'package:remem_me/database/database.dart';
import 'package:remem_me/model/entity.dart';
import 'package:moor_flutter/moor_flutter.dart';


abstract class Entities extends Table {
  IntColumn get id => integer()();
  IntColumn get timestamp => integer().withDefault(Variable(DateTime.now().millisecondsSinceEpoch))();
  BoolColumn get deleted => boolean()();

  @override
  Set<Column> get primaryKey => {id};
}


/// Data Access Object
/// manages all local database Create Read Update Delete (CRUD) operations
abstract class Dao<T extends Entity> {
  Dao(this.table);
  final dbProvider = DatabaseProvider.dbProvider;
  final String table;

  T fromDatabaseJson(Map<String, dynamic> data);


  /// Gets all items
  Future<List<T>> all() async {
    final db = await dbProvider.database;
    List<Map<String, dynamic>> result;
    result = await db.query(table);
    return result.isEmpty
        ? []
        : result.map((item) => fromDatabaseJson(item)).toList();
  }

  /// Tests if table is empty
  Future<bool> isEmpty() async {
    final db = await dbProvider.database;
    List<Map<String, dynamic>> result;
    result = await db.query(table, limit: 1);
    return result.isEmpty;
  }




  /// Adds new record
  Future<int> create(T instance) async {
    final db = await dbProvider.database;
    var result = await db.insert(table, instance.toDatabaseJson());
    return result;
  }

  /// Reads existing record
  Future<T> read(int id) async {
    final db = await dbProvider.database;
    var result = await db.query(table, where: 'id = ?', whereArgs: [id],  limit: 1);
    return result.isNotEmpty ? fromDatabaseJson(result.first) : null;
  }

  /// Updates  record
  Future<int> update(T instance, { int timestamp }) async {
    final db = await dbProvider.database;
    var result = await db.update(table, instance.toDatabaseJson(timestamp: timestamp),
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
  Future<int> deleteAll() async {
    final db = await dbProvider.database;
    var result = await db.delete(
      table,
    );

    return result;
  }
}