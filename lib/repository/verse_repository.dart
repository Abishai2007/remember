import 'package:remem_me/dao/verse_dao.dart';
import 'package:remem_me/model/verse.dart';
import 'package:remem_me/repository/repository.dart';


/// Proxy bridge between different data sources
class VerseRepository extends Repository<Verse> {
  final VerseDao dao = VerseDao();

  Future filter({String query}) => dao.getVerses(query: query);

  Future<int> insert(Verse verse) => dao.create(verse);

  Future<int> update(Verse verse) => dao.update(verse);

  Future delete(int id) => dao.delete(id);

  Future deleteAll() => dao.deleteAll();


}