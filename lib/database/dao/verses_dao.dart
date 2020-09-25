import 'package:moor/moor.dart';
import 'package:remem_me/database/dao/entities_dao.dart';
import 'package:remem_me/database/database.dart';
import 'package:remem_me/database/model/verses.dart';

part 'verses_dao.g.dart';

@UseDao(tables: [
  Verses
], queries: {
  '_countByDeck':
      'SELECT deck_id, COUNT(id) as deck_size FROM verses GROUP BY deck_id'
})
class VersesDao extends EntitiesDao<Verses, Verse> with _$VersesDaoMixin {
  VersesDao(UserDatabase db) : super(db, db.verses);

  /// Gets All Verse items
  /// Searches if query string was passed
  Future<List<Verse>> getVerses(String deckId,
      {List<String> columns, String query}) {
    return (select(verses)..where((verse) => verse.deckId.equals(deckId)))
        .get();
  }

  Future<Map<String, int>> countByDeck() async {
    final result = await _countByDeck().get();
    final map = Map<String, int>();
    result.forEach((row) => map[row.deckId] = row.deckSize);
    return map;
  }
}
