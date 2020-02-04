import 'package:remem_me/database/database.dart';
import 'package:remem_me/repository/preference_repository.dart';
import 'package:rxdart/rxdart.dart';
import 'package:rxdart/subjects.dart';

import 'verse_list_bloc.dart';

/// Business logic for PreferencePage and preferences in general
/// Preferences are loaded after each update/insert operation
/// -> no need to reload them from ui
class PreferenceBloc {
  static PreferenceBloc _instance;
  final _preferenceRepository;
  final _preferences = Map<String, Stream<Preference>>();
  final _doubles = Map<String, Stream<double>>();

  PreferenceBloc._constructor(this._preferenceRepository);

  factory PreferenceBloc(PreferenceRepository preferenceRepository) {
    if (_instance == null) {
      _instance = PreferenceBloc._constructor(preferenceRepository);
    }
    return _instance;
  }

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

  Future<void> loadPreferences() async {
    List<Preference> preferences = await _preferenceRepository.all();
    _preferenceController.sink.add(preferences);
  }

  // EVENTS

  Future updateOrder(ListTab tab, ListOrder order) async {
    await getAndUpdate(tab.toString(), order.toString());
  }

  Future<bool> getAndUpdate(String key, String value) {
    var pref = _getPreference(key);
    if (pref == null) {
      return Future.value(false);
    } else {
      return updateValue(pref, value);
    }
  }

  Future<bool> updateValue(Preference pref, String value) async {
    final success =
        await _preferenceRepository.update(pref.copyWith(value: value));
    if (success) {
      await loadPreferences();
    }
    return success;
  }

  Future<String> create(PreferencesCompanion pref) async {
    final id = await _preferenceRepository.insert(pref);
    if (id != null) {
      await loadPreferences();
    }
    return id;
  }

  void dispose() {
    _preferenceController.close();
  }

  // ACCESSORS

  Preference _getPreference(String key) {
    print('Getting preference $key');
    //todo: final currentDeck = _getPreference('')
    return _preferenceController.value?.firstWhere(
        (pref) => pref.key == key,
        orElse: () => null);
  }

  int getInt(String key) {
    Preference pref = _getPreference(key);
    return (pref != null) ? int.parse(pref.value) : null;
  }

  double getDouble(String key) {
    Preference pref = _getPreference(key);
    return pref != null ? double.parse(pref.value) : null;
  }

  String getString(String key, [String deckId]) {
    Preference pref = _getPreference(key);
    return pref?.value;
  }

  ListOrder getOrder(ListTab tab) => ListOrder.values
      .firstWhere((order) => order.toString() == getString(tab.toString()));
}
