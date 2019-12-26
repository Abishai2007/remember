import 'package:flutter/foundation.dart';
import 'package:moor/moor.dart';
import 'db.dart' // ignore: uri_does_not_exist
    if (dart.library.io) 'package:remem_me/database/mobile_executor.dart'
    if (dart.library.html) 'package:remem_me/database/web_executor.dart' as db;
import 'package:remem_me/dao/deck_dao.dart';
import 'package:remem_me/dao/preference_dao.dart';
import 'package:remem_me/dao/score_dao.dart';
import 'package:remem_me/dao/tag_dao.dart';
import 'package:remem_me/dao/verse_dao.dart';

part 'database.g.dart';

@UseMoor(
    tables: [Decks, Verses, Tags, VerseTagRelations, Preferences, Scores],
    daos: [DecksDao, VersesDao, TagsDao, PreferencesDao, ScoresDao])
class UserDatabase extends _$UserDatabase {
  UserDatabase._init() : super(db.Db.executor());

  static final UserDatabase _instance = UserDatabase._init();

  factory UserDatabase() {
    return _instance;
  }

  @override
  int get schemaVersion => 1;
}
