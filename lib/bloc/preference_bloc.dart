import 'package:remem_me/model/preference.dart';
import 'package:remem_me/repository/preference_repository.dart';
import 'package:rxdart/rxdart.dart';
import 'package:rxdart/subjects.dart';

import 'bloc_provider.dart';

/// Business logic for verse edit page
class PreferenceBloc extends BlocBase {

  final _preferenceRepository = PreferenceRepository();

  // CONTROLLERS

  final _preferenceController = BehaviorSubject<List<Preference>>();

  // STREAMS

  Observable<List<Preference>> get listAll$ => _preferenceController.stream;

  Observable<Preference> _getPreference$(String key) => listAll$
      .map((prefs) => prefs.firstWhere((pref) => pref.key == key))
      .distinct();

  Observable<double> getDouble$(String key) =>
      _getPreference$(key).map((pref) => double.parse(pref.value));

  Observable<int> getInt$(String key) =>
      _getPreference$(key).map((pref) => int.parse(pref.value));

  // SINKS

  Future<void> fetchPreferences() async {
    List<Preference> preferences = await _preferenceRepository.all();
    _preferenceController.sink.add(preferences);
  }

  // EVENTS

  Future<int> getAndUpdate(String key, String value) async {
    var pref = await _getPreference(key);
    return await updateValue(pref, value);
  }

  Future<int> updateValue(Preference pref, String value) async {
    pref.value = value;
    return await _preferenceRepository.update(pref);
  }

  Future<int> set(Preference pref) async {
    return await _preferenceRepository.insert(pref);
  }

  @override
  void dispose() {
    _preferenceController?.close();
  }

  // ACCESSORS

  Future<Preference> _getPreference(String key) async {
    return await _preferenceRepository.get(key);
  }

  Future<int> getInt(String key) async {
    Preference pref = await _getPreference(key);
    if (pref != null) {
      return int.parse((await _getPreference(key)).value);
    }
    return null;
  }
}
