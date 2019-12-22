import 'package:moor/moor.dart';
import 'package:remem_me/database/database.dart';

import 'dao.dart';

part 'deck_dao.g.dart';


class Decks extends Entities {
  TextColumn get title => text()();
  TextColumn get languageRef => text()();
  TextColumn get languagePsg => text()();
  TextColumn get tag => text().nullable()();
  TextColumn get description => text().nullable()();
  TextColumn get website => text().nullable()();
  BoolColumn get published => boolean().withDefault(const Constant(false))();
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
  Future<int> createEntry(DecksCompanion entry) async {
    int id = decks.generateId();
    await into(decks).insert(entry.copyWith(id: Value(id)));
    return id;
  }

  /// Reads existing record
  Future<Deck> readEntry(int id) {
    return (select(decks)..where((deck) => deck.id.equals(id))).getSingle();
  }

  /// Updates  record
  Future<bool> updateEntry(Insertable<Deck> entry) {
    if(entry is DecksCompanion){
      assert(entry.id.value != null);
    } else if(entry is Deck){
      assert(entry.id != null);
    }
    return update(decks).replace(entry);
  }

  /// Deletes record
  Future deleteEntry(int id) {
    return (delete(decks)..where((deck) => deck.id.equals(id))).go();
  }
}
