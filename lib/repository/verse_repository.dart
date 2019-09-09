import 'package:remem_me/dao/verse_dao.dart';
import 'package:remem_me/model/verse.dart';
import 'package:remem_me/repository/repository.dart';


/// Proxy bridge between different data sources
class VerseRepository extends Repository<Verse> {
  final VerseDao dao = VerseDao();

  Future<List<Verse>> filter({String query}) => dao.getVerses(query: query);

}