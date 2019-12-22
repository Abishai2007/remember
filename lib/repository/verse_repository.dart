import 'package:moor/moor.dart';
import 'package:remem_me/dao/verse_dao.dart';
import 'package:remem_me/database/database.dart';


/// Proxy bridge between different data sources
class VerseRepository {
  VerseRepository._constructor();
  static final VerseRepository _instance = VerseRepository._constructor();
  static VerseRepository get instance => _instance;

  final VersesDao dao = VersesDao(UserDatabase());

  Future<List<Verse>> all() => dao.all();

  Future<bool> isEmpty() => dao.isEmpty();

  Future<int> insert(VersesCompanion item) => dao.createEntry(item);

  Future<Verse> read(int id) => dao.readEntry(id);

  Future<bool> update(Insertable<Verse> item, { int timestamp }) => dao.updateEntry(item);

  Future<int> delete(int id) => dao.deleteEntry(id);

  Future<List<Verse>> filter(int deckId, {String query}) => dao.getVerses(deckId, query: query);

  Future<Map<int, int>> countByDeck() => dao.countByDeck();
}