import 'package:remem_me/database/dao/verses_dao.dart';
import 'package:remem_me/database/database.dart';
import 'package:remem_me/repository/entity_repository.dart';


/// Proxy bridge between different data sources
class VerseRepository extends EntityRepository<VersesDao, Verse>{
  VerseRepository._constructor() : super(VersesDao(UserDatabase()));
  static final VerseRepository _instance = VerseRepository._constructor();
  static VerseRepository get instance => _instance;

  Future<List<Verse>> filter(String deckId, {String query}) => dao.getVerses(deckId, query: query);

  Future<Map<String, int>> countByDeck() => dao.countByDeck();
}