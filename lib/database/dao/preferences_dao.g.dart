// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'preferences_dao.dart';

// **************************************************************************
// DaoGenerator
// **************************************************************************

mixin _$PreferencesDaoMixin on DatabaseAccessor<UserDatabase> {
  $PreferencesTable get preferences => attachedDatabase.preferences;
  Selectable<Preference> allOfCurrentDeck() {
    return customSelect(
        'SELECT * FROM preferences WHERE deck_id IS NULL OR deck_id IN (SELECT value FROM preferences WHERE preferences.key = \'prefCurrentDeck\');',
        variables: [],
        readsFrom: {preferences}).map(preferences.mapFromRow);
  }
}
