import 'package:moor/moor.dart';
import 'package:remem_me/dao/deck_dao.dart';
import 'package:remem_me/database/database.dart';

/// Proxy bridge between different data sources
class DeckRepository {
  DeckRepository._constructor();
  static final DeckRepository _instance = DeckRepository._constructor();
  static DeckRepository get instance => _instance;
  final DecksDao dao = DecksDao(UserDatabase());

  Future<List<Deck>> all() => dao.all();

  Future<bool> isEmpty() => dao.isEmpty();

  Future<int> insert(DecksCompanion item) => dao.createEntry(item);

  Future<Deck> read(int id) => dao.readEntry(id);

  Future<bool> update(Insertable<Deck> item, { int timestamp }) => dao.updateEntry(item);

  Future<int> delete(int id) => dao.deleteEntry(id);


}
