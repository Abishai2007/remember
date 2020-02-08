import 'package:moor/moor.dart';
import 'package:remem_me/database/dao/decks_dao.dart';
import 'package:remem_me/database/dao/preferences_dao.dart';
import 'package:remem_me/database/dao/scores_dao.dart';
import 'package:remem_me/database/dao/tags_dao.dart';
import 'package:remem_me/database/dao/verses_dao.dart';
import 'package:remem_me/database/model/decks.dart';
import 'package:remem_me/database/model/preferences.dart';
import 'package:remem_me/database/model/scores.dart';
import 'package:remem_me/database/model/tags.dart';
import 'package:remem_me/database/model/verses.dart';

import 'db.dart' // ignore: uri_does_not_exist
    if (dart.library.io) 'package:remem_me/database/mobile_executor.dart'
    if (dart.library.html) 'package:remem_me/database/web_executor.dart' as db;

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
