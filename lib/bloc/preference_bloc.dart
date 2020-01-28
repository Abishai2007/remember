import 'package:remem_me/database/database.dart';
import 'package:remem_me/repository/preference_repository.dart';
import 'package:rxdart/rxdart.dart';
import 'package:rxdart/subjects.dart';

import 'verse_list_bloc.dart';

/// Business logic for verse edit page
class PreferenceBloc {
  final _preferenceRepository = PreferenceRepository.instance;
  final _preferences = Map<String, Stream<Preference>>();
  final _doubles = Map<String, Stream<double>>();

  // CONTROLLERS

  final _preferenceController = BehaviorSubject<List<Preference>>();

  // STREAMS

  Stream<List<Preference>> get listAll$ => _preferenceController.stream;

  Stream<Preference> _getPreference$(String key) {
    print('Get stream for preference $key');
    _preferences[key] ??= listAll$.map((prefs) =>
        prefs.firstWhere((pref) => pref.key == key, orElse: () => null));
    return _preferences[key].distinct();
  }

  Stream<double> getDouble$(String key) {
    _doubles[key] ??=
        _getPreference$(key).map((pref) => double.parse(pref.value));
    return _doubles[key].distinct();
  }

  Stream<int> getInt$(String key) =>
      _getPreference$(key).map((pref) => int.parse(pref.value));

  Stream<String> getString$(String key) =>
      _getPreference$(key).map((pref) => pref?.value);

  Stream<ListOrder> order$(ListTab tab) =>
      getString$(tab.toString()).map((value) =>
          ListOrder.values.firstWhere((order) => order.toString() == value));

  // SINKS

  Future<void> fetchPreferences() async {
    List<Preference> preferences = await _preferenceRepository.all();
    _preferenceController.sink.add(preferences);
  }

  // EVENTS

  Future updateOrder(ListTab tab, ListOrder order) async {
    await getAndUpdate(tab.toString(), order.toString());
    fetchPreferences();
  }

  Future<bool> getAndUpdate(String key, String value) {
    var pref = _getPreference(key);
    if (pref == null) {
      return Future.value(false);
    } else {
      return updateValue(pref, value);
    }
  }

  Future<bool> updateValue(Preference pref, String value) {
    return _preferenceRepository.update(pref.copyWith(value: value));
  }

  Future<String> create(PreferencesCompanion pref) async {
    return await _preferenceRepository.insert(pref);
  }

  void dispose() {
    _preferenceController.close();
  }

  // ACCESSORS

  Preference _getPreference(String key) {
    print('Getting preference $key');
    return _preferenceController.value
        ?.firstWhere((pref) => pref.key == key, orElse: () => null);
  }

  int getInt(String key) {
    Preference pref = _getPreference(key);
    if (pref != null) {
      return int.parse(_getPreference(key).value);
    }
    return null;
  }

  double getDouble(String key) {
    Preference pref = _getPreference(key);
    if (pref != null) {
      return double.parse(_getPreference(key).value);
    }
    return null;
  }

  String getString(String key) {
    Preference pref = _getPreference(key);
    if (pref != null) {
      return _getPreference(key).value;
    }
    return null;
  }

  ListOrder getOrder(ListTab tab) => ListOrder.values
      .firstWhere((order) => order.toString() == getString(tab.toString()));
}
