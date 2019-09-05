import 'package:remem_me/model/preference.dart';
import 'package:remem_me/repository/preference_repository.dart';
import 'package:rxdart/rxdart.dart';
import 'package:rxdart/subjects.dart';

import 'bloc_provider.dart';

/// Business logic for verse edit page
class PreferenceBloc extends BlocBase {

  final _preferenceController = BehaviorSubject<List<Preference>>();
  final _valueController = BehaviorSubject<String>();
  final _preferenceRepository = PreferenceRepository();

  PreferenceBloc() {
    _preferenceRepository.isEmpty().then(init);
  }

  init(bool isEmpty) async {
    if (isEmpty) {
      final futures = <Future>[];
      futures.add(_preferenceRepository.insert(Preference(
          key: 'reviewFrequency', type: Preference.DOUBLE, value: '2.0')));
      futures.add(_preferenceRepository.insert(
          Preference(key: 'reviewLimit', type: Preference.INT, value: '')));
      Future.wait(futures);
    }
    fetchPreferences();
  }


  // STREAMS

  Observable<List<Preference>> get listAll$ => _preferenceController.stream;

  Observable<String> get value$ => _valueController.stream;

  // SINKS

  Future<void> fetchPreferences() async {
    List<Preference> preferences = await _preferenceRepository.all();
    _preferenceController.sink.add(preferences);
  }

  // EVENTS

  Function(Preference) get save => _preferenceRepository.insert;

  Stream<Preference> get validVerse$ =>
      Observable.combineLatest2(value$, value$, (v, w) => Preference());

  @override
  void dispose() {
    _preferenceController?.close();
    _valueController?.close();
  }
}
