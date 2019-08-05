import 'package:remem_me/database/database.dart';
import 'package:remem_me/model/verse.dart';

class VerseDao {
  final dbProvider = DatabaseProvider.dbProvider;

  //Adds new Verse records
  Future<int> createVerse(Verse verse) async {
    final db = await dbProvider.database;
    var result = db.insert(VERSE_TABLE, verse.toDatabaseJson());
    return result;
  }

  //Get All Verse items
  //Searches if query string was passed
  Future<List<Verse>> getVerses({List<String> columns, String query}) async {
    final db = await dbProvider.database;

    List<Map<String, dynamic>> result;
    if (query != null) {
      if (query.isNotEmpty)
        result = await db.query(VERSE_TABLE,
            columns: columns,
            where: 'passage LIKE ?',
            whereArgs: ["%$query%"]);
    } else {
      result = await db.query(VERSE_TABLE, columns: columns);
    }

    List<Verse> verses = result.isNotEmpty
        ? result.map((item) => Verse.fromDatabaseJson(item)).toList()
        : [];
    return verses;
  }

  //Update Verse record
  Future<int> updateVerse(Verse verse) async {
    final db = await dbProvider.database;

    var result = await db.update(VERSE_TABLE, verse.toDatabaseJson(),
        where: "id = ?", whereArgs: [verse.id]);

    return result;
  }

  //Delete Verse records
  Future<int> deleteVerse(int id) async {
    final db = await dbProvider.database;
    var result = await db.delete(VERSE_TABLE, where: 'id = ?', whereArgs: [id]);

    return result;
  }

  //We are not going to use this in the demo
  Future deleteAllVerses() async {
    final db = await dbProvider.database;
    var result = await db.delete(
      VERSE_TABLE,
    );

    return result;
  }
}