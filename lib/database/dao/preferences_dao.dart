import 'package:moor/moor.dart';
import 'package:remem_me/database/dao/entities_dao.dart';
import 'package:remem_me/database/database.dart';
import 'package:remem_me/database/model/preferences.dart';

part 'preferences_dao.g.dart';

@UseDao(tables: [Preferences], queries: {
  'allOfCurrentDeck':
  'SELECT * FROM preferences WHERE deck_id IS NULL OR deck_id IN '
      '(SELECT value FROM preferences WHERE preferences.key = \'prefCurrentDeck\');'
})
class PreferencesDao extends EntitiesDao<Preferences, Preference>
    with _$PreferencesDaoMixin {
  PreferencesDao(UserDatabase db) : super(db, db.preferences);

  /// lists preferences by deckId
  Future<List<Preference>> listByDeck(String deckId) {
    return (select(preferences)
          ..where((pref) => isNull(pref.deckId) | pref.deckId.equals(deckId)))
        .get();
  }

  /// gets Preference by key
  Future<Preference> getByKey(String key) {
    return (select(preferences)..where((pref) => pref.key.equals(key)))
        .getSingle();
  }

  /// gets the children of a Preference
  Future<Preference> getChildren(String id) {
    return (select(preferences)..where((pref) => pref.parentId.equals(id)))
        .getSingle();
  }
}
