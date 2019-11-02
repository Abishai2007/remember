import 'dart:async';
import 'dart:io';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:remem_me/dao/collection_dao.dart';
import 'package:remem_me/dao/label_dao.dart';
import 'package:remem_me/dao/preference_dao.dart';
import 'package:sqflite/sqflite.dart';
import 'package:remem_me/dao/verse_dao.dart';


class DatabaseProvider {
  static final DatabaseProvider dbProvider = DatabaseProvider();
  Database _database;

  String _entityColumns =
      "id INTEGER PRIMARY KEY, "
      "timestamp INTEGER NOT NULL, "
      "is_deleted INTEGER NOT NULL, ";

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

    await database.execute("CREATE TABLE IF NOT EXISTS ${PreferenceDao.TABLE} ("
        "$_entityColumns"
        "key TEXT NOT NULL, "
        "type TEXT NOT NULL, "
        "value TEXT NOT NULL, "
        "parent_id INTEGER, "
        "FOREIGN KEY (parent_id) REFERENCES ${PreferenceDao.TABLE} (id)"
        ");");

    await database.execute("CREATE TABLE IF NOT EXISTS ${CollectionDao.TABLE} ("
        "$_entityColumns"
        "title TEXT NOT NULL, "
        "language_ref TEXT NOT NULL, "
        "language_psg TEXT NOT NULL, "
        "label TEXT, "
        "description TEXT, "
        "website TEXT, "
        "is_public INTEGER NOT NULL"
        ");");

    await database.execute("CREATE TABLE IF NOT EXISTS ${VerseDao.TABLE} ("
        "$_entityColumns"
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
        ");");

    await database.execute("CREATE TABLE IF NOT EXISTS ${LabelDao.TABLE} ("
        "$_entityColumns"
        "name TEXT NOT NULL, "
        "collection_id INTEGER NOT NULL, "
        "FOREIGN KEY (collection_id) REFERENCES ${CollectionDao.TABLE} (id)"
        ");");

    await database.execute("CREATE TABLE IF NOT EXISTS ${LabelDao.JOIN_TABLE} ("
        "verse_id INTEGER NOT NULL, "
        "label_id INTEGER NOT NULL, "
        "FOREIGN KEY (verse_id) REFERENCES ${VerseDao.TABLE} (id), "
        "FOREIGN KEY (label_id) REFERENCES ${LabelDao.TABLE} (id), "
        "PRIMARY KEY (verse_id, label_id)"
        ") WITHOUT ROWID;");
  }

}
