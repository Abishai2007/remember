import 'package:remem_me/dao/verse_dao.dart';
import 'package:remem_me/model/verse.dart';


/// Proxy bridge between different data sources
class VerseRepository {
  final verseDao = VerseDao();

  Future getAllVerses({String query}) => verseDao.getVerses(query: query);

  Future<int> insertVerse(Verse verse) => verseDao.create(verse);

  Future updateVerse(Verse verse) => verseDao.update(verse);

  Future deleteVerseById(int id) => verseDao.delete(id);

  Future deleteAllVerses() => verseDao.deleteAll();
}