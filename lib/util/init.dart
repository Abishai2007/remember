import 'package:remem_me/bloc/preference_bloc.dart';
import 'package:remem_me/model/preference.dart';

Future<int> initializePreferences(PreferenceBloc prefs) async {
  int installation = DateTime.now().millisecondsSinceEpoch;
  await prefs.set(Preference(
      key: 'prefInstallationTime', type: Preference.INT, value: installation.toString()));
  await prefs.set(Preference(
      key: 'prefReviewFrequency', type: Preference.DOUBLE, value: '2.0'));
  await prefs.set(
      Preference(key: 'prefReviewLimit', type: Preference.INT, value: ''));
  await prefs.set(Preference(
      key: 'prefTextScaleFactor', type: Preference.DOUBLE, value: '1.5'));
  await prefs.set(
      Preference(key: 'prefInverseLength', type: Preference.INT, value: '2'));
  return installation;
}