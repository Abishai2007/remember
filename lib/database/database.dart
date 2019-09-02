import 'dart:async';
import 'dart:io';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:remem_me/dao/preference_dao.dart';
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

    await database.execute("CREATE TABLE IF NOT EXISTS ${VerseDao.TABLE} ("
        "id INTEGER PRIMARY KEY, "
        "timestamp INTEGER NOT NULL, "
        "is_deleted INTEGER NOT NULL, "
        "reference TEXT NOT NULL, "
        "source TEXT, "
        "topic TEXT, "
        "passage TEXT NOT NULL, "
        "committed_on INTEGER, "
        "reviewed_on INTEGER, "
        "due_on INTEGER, "
        "level INTEGER, "
        "collection_id INTEGER, "
        "user_id INTEGER"
//        "FOREIGN KEY(collection_id) REFERENCES collection(id)"
//        "FOREIGN KEY(user_id) REFERENCES user(id)"
        ")");

    await database.execute("CREATE TABLE IF NOT EXISTS ${PreferenceDao.TABLE} ("
        "id INTEGER PRIMARY KEY, "
        "timestamp INTEGER NOT NULL, "
        "is_deleted INTEGER NOT NULL, "
        "key TEXT NOT NULL, "
        "type TEXT NOT NULL, "
        "value TEXT NOT NULL, "
        "user_id INTEGER, "
        "parent_id INTEGER"
//        "FOREIGN KEY(user_id) REFERENCES user(id)"
        ")");
  }
}
