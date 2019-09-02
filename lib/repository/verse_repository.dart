import 'package:remem_me/dao/preference_dao.dart';
import 'package:remem_me/dao/verse_dao.dart';
import 'package:remem_me/model/preference.dart';
import 'package:remem_me/model/verse.dart';


/// Proxy bridge between different data sources
class Repository {
  final verseDao = VerseDao();
  final preferenceDao = PreferenceDao();

  Future getAllVerses({String query}) => verseDao.getVerses(query: query);

  Future<int> insertVerse(Verse verse) => verseDao.create(verse);

  Future<int> updateVerse(Verse verse) => verseDao.update(verse);

  Future deleteVerse(int id) => verseDao.delete(id);

  Future deleteAllVerses() => verseDao.deleteAll();


  Future getPreference(String key) => preferenceDao.getByKey(key);

  Future<int> insertPreference(Preference pref) => preferenceDao.create(pref);

  Future updatePreference(Preference pref) => preferenceDao.update(pref);

  Future deletePreference(int id) => preferenceDao.delete(id);

}