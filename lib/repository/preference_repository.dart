import 'package:moor/moor.dart';
import 'package:remem_me/dao/preferences_dao.dart';
import 'package:remem_me/database/database.dart';


/// Proxy bridge between different data sources
class PreferenceRepository {
  PreferenceRepository._constructor();
  static final PreferenceRepository _instance = PreferenceRepository._constructor();
  static PreferenceRepository get instance => _instance;
  final PreferencesDao dao = PreferencesDao(UserDatabase());

  Future<List<Preference>> all() => dao.all();

  Future<bool> isEmpty() => dao.isEmpty();

  Future<String> insert(PreferencesCompanion item) => dao.createEntry(item);

  Future<Preference> read(String id) => dao.readEntry(id);

  Future<bool> update(Insertable<Preference> item, { int modified }) => dao.updateEntry(item);

  Future<int> delete(String id) => dao.deleteEntry(id);

  Future get(String key) => dao.getByKey(key);

  /// gets Preference by key
  Future<Preference> Function(String) get getByKey => dao.getByKey;

  /// gets the children of a Preference
  Future<Preference> Function(String) get getChildren => dao.getChildren;

}