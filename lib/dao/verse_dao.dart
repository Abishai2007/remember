import 'package:moor/moor.dart';
import 'package:remem_me/database/database.dart';
import 'package:remem_me/util/date.dart';
import 'package:remem_me/util/id.dart';

part 'verse_dao.g.dart';

class Verses extends Table {
  TextColumn get id => text()();

  IntColumn get modified => integer()();

  BoolColumn get modifiedLocally => boolean().withDefault(const Constant(false))();

  BoolColumn get deleted => boolean().withDefault(const Constant(false))();

  TextColumn get reference => text()();

  TextColumn get source => text().nullable()();

  TextColumn get topic => text().nullable()();

  TextColumn get image => text().nullable()();

  TextColumn get passage => text()();

  TextColumn get committedOn => text().nullable()();

  TextColumn get recalledOn => text().nullable()();

  TextColumn get dueOn => text().nullable()();

  IntColumn get level => integer().nullable()();

  TextColumn get deckId => text().customConstraint('REFERENCES decks(id)')();

  @override
  Set<Column> get primaryKey => {id};
}

@UseDao(tables: [
  Verses
], queries: {
  '_countByDeck':
      'SELECT deck_id, COUNT(id) as size FROM verses GROUP BY deck_id'
})
class VersesDao extends DatabaseAccessor<UserDatabase> with _$VersesDaoMixin {
  VersesDao(UserDatabase db) : super(db);

  /// Gets all items
  Future<List<Verse>> all() => select(verses).get();

  /// Tests if table is empty
  Future<bool> isEmpty() async {
    var result = await (select(verses)..limit(1)).get();
    return result.isEmpty;
  }

  /// Adds new record
  Future<String> createEntry(VersesCompanion entry) async {
    String id = entry.id.present ? entry.id.value : IdUtil.generate();
    await into(verses)
        .insert(entry.copyWith(id: Value(id), modified: Value(DateUtil.now())));
    return id;
  }

  /// Reads existing record
  Future<Verse> readEntry(String id) {
    return (select(verses)..where((verse) => verse.id.equals(id))).getSingle();
  }

  /// Updates  record
  Future<bool> updateEntry(Insertable<Verse> entry) {
    final VersesCompanion companion = entry.createCompanion(false);
    assert(companion.id.present);
    return update(verses)
        .replace(companion.copyWith(modified: Value(DateUtil.now())));
  }

  /// Deletes record
  Future deleteEntry(String id) {
    return (delete(verses)..where((verse) => verse.id.equals(id))).go();
  }

  /// Gets All Verse items
  /// Searches if query string was passed
  Future<List<Verse>> getVerses(String deckId,
      {List<String> columns, String query}) {
    return (select(verses)..where((verse) => verse.deckId.equals(deckId)))
        .get();
  }

  Future<Map<String, int>> countByDeck() async {
    final result = await _countByDeck();
    final map = Map<String, int>();
    result.forEach((row) => map[row.deckId] = row.size);
    return map;
  }
}
