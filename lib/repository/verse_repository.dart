import 'package:moor/moor.dart';
import 'package:remem_me/dao/verses_dao.dart';
import 'package:remem_me/database/database.dart';


/// Proxy bridge between different data sources
class VerseRepository {
  VerseRepository._constructor();
  static final VerseRepository _instance = VerseRepository._constructor();
  static VerseRepository get instance => _instance;

  final VersesDao dao = VersesDao(UserDatabase());

  Future<List<Verse>> all() => dao.all();

  Future<bool> isEmpty() => dao.isEmpty();

  Future<String> insert(VersesCompanion item) => dao.createEntry(item);

  Future<Verse> read(String id) => dao.readEntry(id);

  Future<bool> update(Insertable<Verse> item) => dao.updateEntry(item);

  Future<String> delete(String id) => dao.deleteEntry(id);

  Stream<List<Verse>> filter(String deckId, {String query}) => dao.getVerses(deckId, query: query);

  Future<Map<String, int>> countByDeck() => dao.countByDeck();
}