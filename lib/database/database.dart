import 'dart:async';
import 'dart:io';

import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:remem_me/dao/deck_dao.dart';
import 'package:remem_me/dao/tag_dao.dart';
import 'package:remem_me/dao/preference_dao.dart';
import 'package:remem_me/dao/score_dao.dart';
import 'package:remem_me/dao/verse_dao.dart';
import 'package:sqflite/sqflite.dart';
import 'package:moor_flutter/moor_flutter.dart';

part 'database.g.dart';



@UseMoor(tables: [Decks, Verses, Tags, VerseTagRelations, Preferences],
    daos: [DecksDao, VersesDao, TagsDao, PreferencesDao])
class UserDatabase extends _$UserDatabase {
  UserDatabase() : super(FlutterQueryExecutor.inDatabaseFolder(path: 'user.db'));
  @override
  int get schemaVersion => 1;
}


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

    await database.execute(PreferenceDao.CREATE_TABLE);
    await database.execute(DeckDao.CREATE_TABLE);
    await database.execute(VerseDao.CREATE_TABLE);
    await database.execute(TagDao.CREATE_TABLE);
    await database.execute(TagDao.CREATE_JOIN_TABLE);
    await database.execute(ScoreDao.CREATE_TABLE);
  }

}
