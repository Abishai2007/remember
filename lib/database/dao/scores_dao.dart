import 'package:moor/moor.dart';
import 'package:remem_me/database/database.dart';
import 'package:remem_me/database/model/scores.dart';

part 'scores_dao.g.dart';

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
  Future<Score> readEntry(String deckId, int day) {
    return (select(scores)
          ..where((item) => item.deckId.equals(deckId) & item.day.equals(day)))
        .getSingle();
  }

  /// Updates  record
  Future<bool> updateEntry(Score entry) {
    return update(scores).replace(entry);
  }

  /// Get all scores of a deck
  Future<List<Score>> getScores(String deckId) {
    return (select(scores)..where((score) => score.deckId.equals(deckId)))
        .get();
  }
}
