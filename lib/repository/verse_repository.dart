import 'package:remem_me/dao/verse_dao.dart';
import 'package:remem_me/model/verse.dart';
import 'package:remem_me/repository/repository.dart';


/// Proxy bridge between different data sources
class VerseRepository extends Repository<Verse> {
  VerseRepository._constructor();
  static final VerseRepository _instance = VerseRepository._constructor();
  static VerseRepository get instance => _instance;

  final VerseDao dao = VerseDao();

  Future<List<Verse>> filter(int collectionId, {String query}) => dao.getVerses(collectionId, query: query);

  Future<Map<int, int>> countByCollection() => dao.countByCollection();
}