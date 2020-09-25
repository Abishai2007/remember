import 'package:remem_me/database/dao/preferences_dao.dart';
import 'package:remem_me/database/database.dart';
import 'package:remem_me/repository/entity_repository.dart';


/// Proxy bridge between different data sources
class PreferenceRepository extends EntityRepository<PreferencesDao, Preference> {
  PreferenceRepository._constructor() : super(PreferencesDao(UserDatabase()));
  static final PreferenceRepository _instance = PreferenceRepository._constructor();
  static PreferenceRepository get instance => _instance;

  ///  gets all preferences of the current Deck
  Future<List<Preference>> allOfCurrentDeck() => dao.allOfCurrentDeck().get();

  /// gets Preference by key
  Future<Preference> getByKey(String key) => dao.getByKey(key);

  /// gets the children of a Preference
  Future<Preference> getChildren(String id) => dao.getChildren(id);

}