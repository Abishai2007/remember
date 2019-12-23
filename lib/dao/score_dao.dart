import 'package:moor_flutter/moor_flutter.dart';
import 'package:remem_me/database/database.dart';

part 'score_dao.g.dart';

class Scores extends Table {
  IntColumn get deckId => integer().customConstraint('REFERENCES decks(id)')();

  IntColumn get day => integer()();

  IntColumn get sum => integer()();

  IntColumn get modified => integer()();

  @override
  Set<Column> get primaryKey => {deckId, day};

  @override
  bool get withoutRowId => true;
}

/// Data Access Object
/// manages all local database Create Read Update Delete (CRUD) operations
@UseDao(tables: [Scores])
class ScoresDao extends DatabaseAccessor<UserDatabase> with _$ScoresDaoMixin {
  ScoresDao(UserDatabase db) : super(db);

  /// Gets all items
  Future<List<Score>> all() => select(scores).get();

  /// Tests if table is empty
  Future<bool> isEmpty() async {
    var result = await (select(scores)..limit(1)).get();
    return result.isEmpty;
  }

  /// Adds new record
  Future<int> createEntry(Insertable<Score> entry) {
    return into(scores).insert(entry);
  }

  /// Reads existing record
  Future<Score> readEntry(int deckId, int day) {
    return (select(scores)
          ..where((item) => item.deckId.equals(deckId) & item.day.equals(day)))
        .getSingle();
  }

  /// Updates  record
  Future<bool> updateEntry(Score entry) {
    return update(scores).replace(entry);
  }

  /// Get all scores of a deck
  Future<List<Score>> getScores(int deckId) {
    return (select(scores)..where((score) => score.deckId.equals(deckId)))
        .get();
  }
}
