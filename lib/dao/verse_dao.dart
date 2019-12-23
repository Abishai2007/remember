import 'package:flake_uuid/flake_uuid.dart';
import 'package:moor/moor.dart';
import 'package:remem_me/database/database.dart';

part 'verse_dao.g.dart';

class Verses extends Table {
  IntColumn get id => integer()();

  DateTimeColumn get timestamp => dateTime().withDefault(currentDateAndTime)();

  BoolColumn get deleted => boolean().withDefault(const Constant(false))();

  TextColumn get reference => text()();

  TextColumn get source => text().nullable()();

  TextColumn get topic => text().nullable()();

  TextColumn get image => text().nullable()();

  TextColumn get passage => text()();

  DateTimeColumn get committedOn => dateTime().nullable()();

  DateTimeColumn get recalledOn => dateTime().nullable()();

  DateTimeColumn get dueOn => dateTime().nullable()();

  IntColumn get level => integer().nullable()();

  IntColumn get deckId => integer().customConstraint('REFERENCES decks(id)')();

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
  Future<int> createEntry(VersesCompanion entry) async {
    int id = flake64.nextInt();
    await into(verses).insert(entry.copyWith(id: Value(id)));
    return id;
  }

  /// Reads existing record
  Future<Verse> readEntry(int id) {
    return (select(verses)..where((verse) => verse.id.equals(id))).getSingle();
  }

  /// Updates  record
  Future<bool> updateEntry(Insertable<Verse> entry) {
    if (entry is VersesCompanion) {
      assert(entry.id.value != null);
    } else if (entry is Verse) {
      assert(entry.id != null);
    }
    return update(verses).replace(entry);
  }

  /// Deletes record
  Future deleteEntry(int id) {
    return (delete(verses)..where((verse) => verse.id.equals(id))).go();
  }

  /// Gets All Verse items
  /// Searches if query string was passed
  Future<List<Verse>> getVerses(int deckId,
      {List<String> columns, String query}) {
    return (select(verses)..where((verse) => verse.deckId.equals(deckId)))
        .get();
  }

  Future<Map<int, int>> countByDeck() async {
    final result = await _countByDeck();
    final map = Map<int, int>();
    result.forEach((row) => map[row.deckId] = row.size);
    return map;
  }
}
