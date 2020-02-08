import 'package:remem_me/database/dao/preferences_dao.dart';
import 'package:remem_me/database/database.dart';
import 'package:remem_me/repository/entity_repository.dart';


/// Proxy bridge between different data sources
class PreferenceRepository extends EntityRepository<PreferencesDao, Preference> {
  PreferenceRepository._constructor() : super(PreferencesDao(UserDatabase()));
  static final PreferenceRepository _instance = PreferenceRepository._constructor();
  static PreferenceRepository get instance => _instance;

  /// gets Preference by key
  Future<Preference> Function(String) get getByKey => dao.getByKey;

  /// gets the children of a Preference
  Future<Preference> Function(String) get getChildren => dao.getChildren;

}