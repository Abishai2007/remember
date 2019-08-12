import 'dart:async';
import 'dart:io';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:remem_me/dao/verse_dao.dart';


class DatabaseProvider {
  static final DatabaseProvider dbProvider = DatabaseProvider();
  Database _database;

  Future<Database> get database async {
    if (_database != null) return _database;
    _database = await createDatabase();
    return _database;
  }

  createDatabase() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    //"remem_me.db is our database instance name
    String path = join(documentsDirectory.path, "remem_me.db");
    var database = await openDatabase(path,
        version: 1, onCreate: initDB, onUpgrade: onUpgrade);
    return database;
  }

  //This is optional, and only used for changing DB schema migrations
  void onUpgrade(Database database, int oldVersion, int newVersion) {
    if (newVersion > oldVersion) {}
  }

  void initDB(Database database, int version) async {
    await database.execute("CREATE TABLE ${VerseDao.TABLE} ("
        "id NOT NULL INTEGER PRIMARY KEY, "
        "timestamp NOT NULL INTEGER, "
        "deleted NOT NULL INTEGER, "
        "reference NOT NULL TEXT, "
        "source TEXT, "
        "topic TEXT, "
        "passage NOT NULL TEXT, "
        "committed TEXT, "
        "review TEXT, "
        "due TEXT, "
        "level INTEGER, "
        "collection_id INTEGER, "
        "user_id INTEGER"
        ")");
  }
}
