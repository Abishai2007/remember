import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:moor/moor.dart';
import 'package:remem_me/database/database.dart';
import 'package:remem_me/util/const.dart';
import 'package:rxdart/rxdart.dart';

import 'preference_bloc.dart';

enum ReplicationState { LOGGED_OUT, STALE, SYNCHRONIZING, UP_TO_DATE, FAILED }

/// Business logic for replication and login dialog
class ReplicationBloc {
  ReplicationBloc(this.prefs) {
    _subscription = prefs.getString$('access_token').listen((token) {
      if(token != null && token.isNotEmpty) {
        _replicationStateController.sink.add(ReplicationState.STALE);
      } else {
        _replicationStateController.sink.add(ReplicationState.LOGGED_OUT);
      }
    });
  }

  final PreferenceBloc prefs;
  StreamSubscription<String> _subscription;

  void dispose() {
    _subscription.cancel();
    _replicationStateController.close();
  }

  // CONTROLLERS

  final _replicationStateController = BehaviorSubject<ReplicationState>();

  // STREAMS

  Stream<ReplicationState> get state$ => _replicationStateController.stream;

  // SINKS

  void Function(ReplicationState) get setReplicationState => _replicationStateController.sink.add;

/*  fetchTags() async {
    final int deckId = prefs.getInt('prefCurrentDeck');
    if (deckId != null) {
      final tags = await _tagRepository.list(deckId);
      setTags(tags);
    }
  }*/

  // EVENTS

  Future<void> login(Map<String, String> credentials) async {
    final response = await http.post('http://192.168.1.106:8080/login',
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(credentials));
    final data = json.decode(response.body);
    ['username', 'access_token', 'refresh_token', 'token_type']
        .forEach((key) async {
      await _setPreference(key, data[key]);
    });
    prefs.fetchPreferences();
  }

  Future<void> logout() async {
    ['username', 'access_token', 'refresh_token', 'token_type']
        .forEach((key) async {
      await _setPreference(key, '');
    });
    prefs.fetchPreferences();
  }

  Future<void> _setPreference(String key, String value) async {
    if(!(await prefs.getAndUpdate(key, value))) {
      prefs.create(PreferencesCompanion(
          key: Value(key), value: Value(value), type: Value(PREF_HIDDEN)));
    }
  }
}
