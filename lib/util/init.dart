import 'package:moor/moor.dart';
import 'package:remem_me/bloc/preference_bloc.dart';
import 'package:remem_me/bloc/verse_list_bloc.dart';
import 'package:remem_me/database/database.dart';

import 'const.dart';

Future<int> initializeGeneralPreferences(PreferenceBloc prefs) async {
  int installation = DateTime.now().millisecondsSinceEpoch;
  await prefs.create(PreferencesCompanion(
      key: Value('prefInstallationTime'),
      type: Value(PREF_INT),
      value: Value(installation.toString())));
  await prefs.create(PreferencesCompanion(
      key: Value('prefTextScaleFactor'),
      type: Value(PREF_DOUBLE),
      value: Value('1.0')));
  await prefs.create(PreferencesCompanion(
      key: Value('access_token'), type: Value(PREF_HIDDEN), value: Value('')));
  await prefs.create(PreferencesCompanion(
      key: Value('token_type'), type: Value(PREF_HIDDEN), value: Value('')));
  return installation;
}

Future<void> initializeDeckPreferences(PreferenceBloc prefs, String deckId) async {
  await prefs.create(PreferencesCompanion(
      deckId: Value(deckId),
      key: Value('prefReviewFrequency'),
      type: Value(PREF_DOUBLE),
      value: Value('2.0')));
  await prefs.create(PreferencesCompanion(
      deckId: Value(deckId),
      key: Value('prefReviewLimit'),
      type: Value(PREF_INT),
      value: Value('')));
  await prefs.create(PreferencesCompanion(
      deckId: Value(deckId),
      key: Value('prefInverseLength'),
      type: Value(PREF_INT),
      value: Value('2')));
  await prefs.create(PreferencesCompanion(
      deckId: Value(deckId),
      key: Value(ListTab.NEW.toString()),
      type: Value(PREF_STRING),
      value: Value(ListOrder.ALPHABETICAL.toString())));
  await prefs.create(PreferencesCompanion(
      deckId: Value(deckId),
      key: Value(ListTab.DUE.toString()),
      type: Value(PREF_STRING),
      value: Value(ListOrder.ALPHABETICAL.toString())));
  await prefs.create(PreferencesCompanion(
      deckId: Value(deckId),
      key: Value(ListTab.KNOWN.toString()),
      type: Value(PREF_STRING),
      value: Value(ListOrder.ALPHABETICAL.toString())));
  await prefs.create(PreferencesCompanion(
      deckId: Value(deckId),
      key: Value(ListTab.ALL.toString()),
      type: Value(PREF_STRING),
      value: Value(ListOrder.ALPHABETICAL.toString())));
}
