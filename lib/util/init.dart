import 'package:moor_flutter/moor_flutter.dart';
import 'package:remem_me/bloc/preference_bloc.dart';
import 'package:remem_me/database/database.dart';

import 'const.dart';

Future<int> initializePreferences(PreferenceBloc prefs) async {
  int installation = DateTime.now().millisecondsSinceEpoch;
  await prefs.set(PreferencesCompanion(
      key: Value('prefInstallationTime'), type: Value(PREF_INT), value: Value(installation.toString())));
  await prefs.set(PreferencesCompanion(
      key: Value('prefReviewFrequency'), type: Value(PREF_DOUBLE), value: Value('2.0')));
  await prefs.set(
      PreferencesCompanion(key: Value('prefReviewLimit'), type: Value(PREF_INT), value: Value('')));
  await prefs.set(PreferencesCompanion(
      key: Value('prefTextScaleFactor'), type: Value(PREF_DOUBLE), value: Value('1.5')));
  await prefs.set(
      PreferencesCompanion(key: Value('prefInverseLength'), type: Value(PREF_INT), value: Value('2')));
  return installation;
}