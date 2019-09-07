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
    }
    fetchPreferences();
  }

  final _preferenceRepository = PreferenceRepository();

  // CONTROLLERS

  final _preferenceController = BehaviorSubject<List<Preference>>();

  // STREAMS

  Observable<List<Preference>> get listAll$ => _preferenceController.stream;

  // SINKS

  Future<void> fetchPreferences() async {
    List<Preference> preferences = await _preferenceRepository.all();
    _preferenceController.sink.add(preferences);
  }

  // EVENTS

  void onValueChanged(Preference pref, String value) async {
    pref.value = value;
    await _preferenceRepository.update(pref);
  }

  @override
  void dispose() {
    _preferenceController?.close();
  }
}
