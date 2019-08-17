import 'package:remem_me/database/database.dart';
import 'package:remem_me/model/verse.dart';

import 'dao.dart';

class VerseDao extends Dao {
  static const TABLE = 'verse';

  VerseDao() : super(TABLE);

  final dbProvider = DatabaseProvider.dbProvider;


  //Get All Verse items
  //Searches if query string was passed
  Future<List<Verse>> getVerses({List<String> columns, String query}) async {
    final db = await dbProvider.database;

    List<Map<String, dynamic>> result;
    if (query != null) {
      if (query.isNotEmpty)
        result = await db.query(TABLE,
            columns: columns,
            where: 'passage LIKE ?',
            whereArgs: ["%$query%"]);
    } else {
      result = await db.query(TABLE, columns: columns);
    }

    List<Verse> verses = result.isNotEmpty
        ? result.map((item) => Verse.fromDatabaseJson(item)).toList()
        : [];
    return verses;
  }

}