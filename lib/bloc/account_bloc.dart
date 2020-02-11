import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:moor/moor.dart';
import 'package:remem_me/database/database.dart';
import 'package:remem_me/repository/deck_repository.dart';
import 'package:remem_me/repository/score_repository.dart';
import 'package:remem_me/repository/tag_repository.dart';
import 'package:remem_me/repository/verse_repository.dart';
import 'package:remem_me/util/const.dart';
import 'package:rxdart/rxdart.dart';

import 'preference_bloc.dart';

enum ReplicationState { LOGGED_OUT, STALE, SYNCHRONIZING, IMPORTING, UP_TO_DATE, SYNC_FAILED, IMPORT_FAILED }

class VerseDTO {
  VerseDTO(this.verse, this.tagIds);

  final Verse verse;
  final List<String> tagIds;
}

class ReplicationContentDTO {
  ReplicationContentDTO(this.decks, this.tags, this.verses);

  final Iterable<Deck> decks;
  final Iterable<Tag> tags;
  final Iterable<VerseDTO> verses;

  factory ReplicationContentDTO.fromJson(Map<String, dynamic> json) {
    final decks = <Deck>[];
    final tags = <Tag>[];
    final verses = <VerseDTO>[];
    json['decks'].forEach((obj) {
      decks.add(Deck.fromJson(obj));
    });
    json['tags'].forEach((obj) {
      tags.add(Tag.fromJson(obj));
    });
    json['verses'].forEach((obj) {
      final tagIds = <String>[];
      if (obj['tags'] != null) {
        obj['tags'].forEach((tagId) => tagIds.add(tagId as String));
      }
      verses.add(VerseDTO(Verse.fromJson(obj), tagIds));
    });
    return ReplicationContentDTO(decks, tags, verses);
  }
}

/// Business logic for replication and login dialog
class AccountBloc {
  AccountBloc(this.verseRepository, this.deckRepository, this.tagRepository,
      this.scoreRepository, this.prefs) {
    _subscription = prefs.getString$('access_token').listen((token) {
      if (token != null && token.isNotEmpty) {
        _replicationStateController.sink.add(ReplicationState.STALE);
      } else {
        _replicationStateController.sink.add(ReplicationState.LOGGED_OUT);
      }
    });
  }

  final PreferenceBloc prefs;
  final VerseRepository verseRepository;
  final DeckRepository deckRepository;
  final TagRepository tagRepository;
  final ScoreRepository scoreRepository;
  StreamSubscription<String> _subscription;

  void dispose() {
    _subscription.cancel();
    _replicationStateController.close();
  }

  // CONTROLLERS

  final _replicationStateController = BehaviorSubject<ReplicationState>();



  // STREAMS

  Stream<ReplicationState> get replicationState$ =>
      _replicationStateController.stream
          .doOnData((state) => print('Getting ReplicationState: $state'));



  // SINKS

  void setReplicationState(ReplicationState state) {
    print('Setting ReplicationState: $state');
    _replicationStateController.sink.add(state);
  }



  // EVENTS

  Future<void> replicate() async {
    setReplicationState(ReplicationState.SYNCHRONIZING);
    final token = prefs.getString('access_token');
    final tokenType = prefs.getString('token_type');
    final uri = Uri.http(
        RM_SERVER, '/replicate/content', {'since': '0', 'device': '1'});
    final response = await http.get(uri,
        headers: {'Authorization': '$tokenType $token', 'X-API-VERSION': '1'});
    print('Response status: ${response.statusCode}');
    final data = json.decode(utf8.decode(response.bodyBytes));
    print('Response data: $data');
    final dto = ReplicationContentDTO.fromJson(data);
    print('dto ${dto.toString()}');
    _replicateDTO(dto);
  }

  Future<String> login(Map<String, String> credentials) async {
    final uri = Uri.http(RM_SERVER, '/login');
    final response = await http.post(uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(credentials));
    final data = json.decode(response.body);
    ['username', 'access_token', 'refresh_token', 'token_type']
        .forEach((key) async {
      await _setPreference(key, data[key]);
    });
    return response.statusCode == 200 ? null : 'account.login.error';
  }

  Future<String> import(Map<String, String> credentials) async {
    setReplicationState(ReplicationState.IMPORTING);
    final token = prefs.getString('access_token');
    final tokenType = prefs.getString('token_type');
    final uri = Uri.http(
        RM_SERVER, '/import/${credentials['username']}', {'password': credentials['password'], 'device': 'E68C9AFA-E402-40B5-8686-0BD7AD8222AD', 'deck': '1'});
    final response = await http.get(uri,
        headers: {'Authorization': '$tokenType $token', 'X-API-VERSION': '1'});
    if(response.statusCode == 200) {
      replicate();
      return null;
    } else {
      setReplicationState(ReplicationState.IMPORT_FAILED);
      return 'account.importLegacy.error';
    }
  }

  Future<void> logout() async {
    ['username', 'access_token', 'refresh_token', 'token_type']
        .forEach((key) async {
      await _setPreference(key, '');
    });
  }

  Future<void> _setPreference(String key, String value) async {
    if (!(await prefs.getAndUpdate(key, value))) {
      await prefs.create(PreferencesCompanion(
          key: Value(key), value: Value(value), type: Value(PREF_HIDDEN)));
    }
  }

  void _replicateDTO(ReplicationContentDTO dto) async {
    await Future.forEach(dto.decks,
        (deck) async => await _replicateEntity(deckRepository, deck));
    await Future.forEach(
        dto.tags, (tag) async => await _replicateEntity(tagRepository, tag));
    await Future.forEach(dto.verses, (verse) async {
      await _replicateEntity(verseRepository, verse.verse);
      // todo: clear and attach tags for updated verses
      verse.tagIds.forEach((tagId) async =>
          await tagRepository.attachTags([verse.verse.id], verse.tagIds));
    });
    setReplicationState(ReplicationState.UP_TO_DATE);
  }

  Future<void> _replicateEntity(dynamic repository, dynamic remote) async {
    final local = await repository.read(remote.id);
    final companion = remote.createCompanion(false);
    if (local == null) {
      repository.insert(companion);
    } else if (remote.modified > local.modified) {
      repository.update(companion);
    }
    return;
  }
}
