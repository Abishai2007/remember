import 'package:remem_me/dao/preference_dao.dart';
import 'package:remem_me/model/preference.dart';
import 'package:remem_me/repository/repository.dart';


/// Proxy bridge between different data sources
class PreferenceRepository extends Repository<Preference> {
  PreferenceRepository._constructor();
  static final PreferenceRepository _instance = PreferenceRepository._constructor();
  static PreferenceRepository get instance => _instance;
  final PreferenceDao dao = PreferenceDao();

  Future get(String key) => dao.getByKey(key);
}