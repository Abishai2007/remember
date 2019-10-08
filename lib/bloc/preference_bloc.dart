import 'package:remem_me/model/preference.dart';
import 'package:remem_me/repository/preference_repository.dart';
import 'package:rxdart/rxdart.dart';
import 'package:rxdart/subjects.dart';

import 'bloc_provider.dart';

/// Business logic for verse edit page
class PreferenceBloc extends BlocBase {
  PreferenceBloc() {
    _preferenceRepository.isEmpty().then(init);
  }

  init(bool isEmpty) async {
    if (isEmpty) {
      await _preferenceRepository.insert(Preference(
          key: 'prefReviewFrequency', type: Preference.DOUBLE, value: '2.0'));
      await _preferenceRepository.insert(
          Preference(key: 'prefReviewLimit', type: Preference.INT, value: ''));
      await _preferenceRepository.insert(Preference(
          key: 'textScaleFactor', type: Preference.DOUBLE, value: '1.5'));
      await _preferenceRepository.insert(Preference(
          key: 'inverseLength', type: Preference.INT, value: '2'));
    }
    fetchPreferences();
  }

  final _preferenceRepository = PreferenceRepository();

  // CONTROLLERS

  final _preferenceController = BehaviorSubject<List<Preference>>();

  // STREAMS

  Observable<List<Preference>> get listAll$ => _preferenceController.stream;

  Observable<Preference> _getPreference$(String key) =>
      listAll$.map((prefs) => prefs.firstWhere((pref) => pref.key == key)).distinct();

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

  @override
  void dispose() {
    _preferenceController?.close();
  }

  // ACCESSORS

  Future<Preference> _getPreference(String key) async {
    return await _preferenceRepository.get(key);
  }

  Future<int> getInt(String key) async {
    return int.parse((await _getPreference(key)).value);
  }






}
