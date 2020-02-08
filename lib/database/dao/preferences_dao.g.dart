// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'preferences_dao.dart';

// **************************************************************************
// DaoGenerator
// **************************************************************************

mixin _$PreferencesDaoMixin on DatabaseAccessor<UserDatabase> {
  $PreferencesTable get preferences => db.preferences;
  Preference _rowToPreference(QueryRow row) {
    return Preference(
      id: row.readString('id'),
      modified: row.readInt('modified'),
      deleted: row.readBool('deleted'),
      key: row.readString('key'),
      type: row.readString('type'),
      value: row.readString('value'),
      deckId: row.readString('deck_id'),
      parentId: row.readString('parent_id'),
    );
  }

  Selectable<Preference> allOfCurrentDeckQuery() {
    return customSelectQuery(
        'SELECT * FROM preferences WHERE deck_id IS NULL OR deck_id IN (SELECT value FROM preferences WHERE preferences.key = \'prefCurrentDeck\');',
        variables: [],
        readsFrom: {preferences}).map(_rowToPreference);
  }

  Future<List<Preference>> allOfCurrentDeck() {
    return allOfCurrentDeckQuery().get();
  }

  Stream<List<Preference>> watchAllOfCurrentDeck() {
    return allOfCurrentDeckQuery().watch();
  }
}
