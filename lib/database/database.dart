import 'package:moor/moor_web.dart';
//import 'package:moor_flutter/moor_flutter.dart';
import 'package:remem_me/dao/deck_dao.dart';
import 'package:remem_me/dao/preference_dao.dart';
import 'package:remem_me/dao/score_dao.dart';
import 'package:remem_me/dao/tag_dao.dart';
import 'package:remem_me/dao/verse_dao.dart';

part 'database.g.dart';



@UseMoor(tables: [Decks, Verses, Tags, VerseTagRelations, Preferences, Scores],
    daos: [DecksDao, VersesDao, TagsDao, PreferencesDao, ScoresDao])
class UserDatabase extends _$UserDatabase {
//   UserDatabase._init() : super(FlutterQueryExecutor.inDatabaseFolder(path: 'user.db'));
  UserDatabase._init() : super(WebDatabase('user.db'));

  static final UserDatabase _instance = UserDatabase._init();

  factory UserDatabase() {
    return _instance;
  }
  
  @override
  int get schemaVersion => 1;
}


