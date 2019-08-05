import 'package:remem_me/dao/verse_dao.dart';
import 'package:remem_me/model/verse.dart';

class VerseRepository {
  final verseDao = VerseDao();

  Future getAllVerses({String query}) => verseDao.getVerses(query: query);

  Future insertVerse(Verse verse) => verseDao.createVerse(verse);

  Future updateVerse(Verse verse) => verseDao.updateVerse(verse);

  Future deleteVerseById(int id) => verseDao.deleteVerse(id);

  //We are not going to use this in the demo
  Future deleteAllVerses() => verseDao.deleteAllVerses();
}