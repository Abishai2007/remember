import 'package:moor/moor.dart';
import 'package:remem_me/database/database.dart';
import 'package:remem_me/util/date.dart';
import 'package:remem_me/util/id.dart';

part 'preference_dao.g.dart';

class Preferences extends Table {
  IntColumn get id => integer()();

  IntColumn get modified => integer()();

  BoolColumn get deleted => boolean().withDefault(const Constant(false))();

  TextColumn get key => text()();

  TextColumn get type => text()();

  TextColumn get value => text()();

  IntColumn get parentId => integer()
      .nullable()
      .customConstraint('NULL REFERENCES preferences(id)')();

  @override
  Set<Column> get primaryKey => {id};
}

@UseDao(tables: [Preferences])
class PreferencesDao extends DatabaseAccessor<UserDatabase>
    with _$PreferencesDaoMixin {
  PreferencesDao(UserDatabase db) : super(db);

  /// Gets all items
  Future<List<Preference>> all() => select(preferences).get();

  /// Tests if table is empty
  Future<bool> isEmpty() async {
    var result = await (select(preferences)..limit(1)).get();
    return result.isEmpty;
  }

  /// Adds new record
  Future<int> createEntry(PreferencesCompanion entry) async {
    int id = IdUtil.generate();
    await into(preferences)
        .insert(entry.copyWith(id: Value(id), modified: Value(DateUtil.now())));
    return id;
  }

  /// Reads existing record
  Future<Preference> readEntry(int id) {
    return (select(preferences)
          ..where((preference) => preference.id.equals(id)))
        .getSingle();
  }

  /// Updates  record
  Future<bool> updateEntry(Insertable<Preference> entry) {
    final PreferencesCompanion companion = entry.createCompanion(false);
    assert(companion.id.present);
    return update(preferences)
        .replace(companion.copyWith(modified: Value(DateUtil.now())));
  }

  /// Deletes record
  Future deleteEntry(int id) {
    return (delete(preferences)
          ..where((preference) => preference.id.equals(id)))
        .go();
  }

  /// gets Preference by key
  Future<Preference> getByKey(String key) {
    return (select(preferences)..where((pref) => pref.key.equals(key)))
        .getSingle();
  }

  /// gets the children of a Preference
  Future<Preference> getChildren(int id) {
    return (select(preferences)..where((pref) => pref.parentId.equals(id)))
        .getSingle();
  }
}
