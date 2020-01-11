import 'package:moor/moor.dart';
import 'package:remem_me/database/database.dart';
import 'package:remem_me/util/date.dart';
import 'package:remem_me/util/id.dart';

part 'deck_dao.g.dart';

class Decks extends Table {
  TextColumn get id => text()();

  IntColumn get modified => integer()();

  BoolColumn get modifiedLocally => boolean().withDefault(const Constant(false))();

  BoolColumn get deleted => boolean().withDefault(const Constant(false))();

  TextColumn get title => text()();

  TextColumn get languageRef => text()();

  TextColumn get languagePsg => text()();

  TextColumn get tag => text().nullable()();

  TextColumn get description => text().nullable()();

  TextColumn get website => text().nullable()();

  BoolColumn get published => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@UseDao(tables: [Decks])
class DecksDao extends DatabaseAccessor<UserDatabase> with _$DecksDaoMixin {
  DecksDao(UserDatabase db) : super(db);

  /// Gets all items
  Future<List<Deck>> all() => select(decks).get();

  /// Tests if table is empty
  Future<bool> isEmpty() async {
    var result = await (select(decks)..limit(1)).get();
    return result.isEmpty;
  }

  /// Adds new record
  Future<String> createEntry(DecksCompanion entry) async {
    String id = entry.id.present ? entry.id.value : IdUtil.generate();
    await into(decks)
        .insert(entry.copyWith(id: Value(id), modified: Value(DateUtil.now())));
    return id;
  }

  /// Reads existing record
  Future<Deck> readEntry(String id) {
    return (select(decks)..where((deck) => deck.id.equals(id))).getSingle();
  }

  /// Updates  record
  Future<bool> updateEntry(Insertable<Deck> entry) {
    final DecksCompanion companion = entry.createCompanion(false);
    assert(companion.id.present);
    return update(decks)
        .replace(companion.copyWith(modified: Value(DateUtil.now())));
  }

  /// Deletes record
  Future deleteEntry(String id) {
    return (delete(decks)..where((deck) => deck.id.equals(id))).go();
  }
}
