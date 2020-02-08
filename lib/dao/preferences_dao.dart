import 'package:moor/moor.dart';
import 'package:remem_me/dao/entities_dao.dart';
import 'package:remem_me/database/database.dart';
import 'package:remem_me/model/preferences.dart';

part 'preferences_dao.g.dart';

@UseDao(tables: [Preferences], queries: {
  'allOfCurrentDeck':
  'SELECT * FROM preferences WHERE deck_id IN '
      '(SELECT value FROM preferences WHERE preferences.key = \'prefCurrentDeck\');'
})
class PreferencesDao extends EntitiesDao<Preferences, Preference>
    with _$PreferencesDaoMixin {
  PreferencesDao(UserDatabase db) : super(db, db.preferences);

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
