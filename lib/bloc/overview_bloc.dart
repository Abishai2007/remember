import 'dart:async';
import 'dart:math';

import 'package:moor_flutter/moor_flutter.dart';
import 'package:remem_me/bloc/preference_bloc.dart';
import 'package:remem_me/database/database.dart';
import 'package:remem_me/repository/deck_repository.dart';
import 'package:remem_me/repository/tag_repository.dart';
import 'package:remem_me/repository/score_repository.dart';
import 'package:remem_me/repository/verse_repository.dart';
import 'package:remem_me/util/const.dart';
import 'package:remem_me/util/date.dart';
import 'package:remem_me/util/init.dart';
import 'package:remem_me/util/sample_data.dart';
import 'package:remem_me/util/string.dart';
import 'package:rxdart/rxdart.dart';
import 'package:tuple/tuple.dart';

import 'verse_list_bloc.dart';

/// Business logic for overview and flashcard page
class OverviewBloc extends VerseListBloc {
  static OverviewBloc _instance;
  final VerseRepository verseRepository;
  final DeckRepository deckRepository;
  final TagRepository tagRepository;
  final ScoreRepository scoreRepository;
  final _deckController = BehaviorSubject<List<Deck>>();
  final _currentDeckController = BehaviorSubject<Deck>();
  final _tagController = BehaviorSubject<List<Tag>>();
  final _selectedTagController = BehaviorSubject<List<int>>();

  OverviewBloc._constructor(this.verseRepository, this.deckRepository,
      this.tagRepository, this.scoreRepository, PreferenceBloc prefs)
      : super(prefs) {
    print('Creating ${this.toString()} ${this.hashCode}');
  }

  factory OverviewBloc(
      VerseRepository verseRepository,
      DeckRepository deckRepository,
      TagRepository tagRepository,
      ScoreRepository scoreRepository,
      PreferenceBloc prefs) {
    if (_instance == null) {
      _instance = OverviewBloc._constructor(verseRepository,
          deckRepository, tagRepository, scoreRepository, prefs);
    }
    return _instance;
  }

  /// Initializes the bloc asynchronously
  /// Call it after constructor call
  ///
  /// * with await if you want to use it immediately (e.g. in tests)
  /// * without await if it will be used later (e.g. when creating ui)
  ///
  Future<void> init() async {
    await prefs.fetchPreferences();
    int installation = prefs.getInt('prefInstallationTime');
    if (installation == null) {
      await initializePreferences(prefs);
      await addSampleData(prefs);
    }
    flashcardMode = FlashcardMode.SINGLE;
    setTab(ListTab.NEW);
    await fetchDecks();
    await fetchCurrentDeck();
    await fetchTags();
    fetchVerses();
  }

  @override
  dispose() {
    super.dispose();
    print('Disposing of ${this.toString()} ${this.hashCode}');
    _deckController.close();
    _currentDeckController.close();
    _tagController.close();
    _selectedTagController.close();
  }

  // STREAMS

  Observable<List<Deck>> get decks$ => _deckController.stream;

  Observable<Deck> get currentDeck$ =>
      _currentDeckController.stream;

  Observable<List<Tuple2<Deck, int>>> get deckInfo$ =>
      Observable.fromFuture(verseRepository.countByDeck()).withLatestFrom(
          decks$,
          (sizes, List<Deck> decks) => decks
              .where((deck) =>
                  deck.id != _currentDeckController.value.id)
              .map(
                  (deck) => Tuple2(deck, sizes[deck.id] ?? 0))
              .toList());

  Observable<List<Tag>> get tags$ => _tagController.stream;

  Observable<List<int>> get selectedTags$ => _selectedTagController.stream;

  Observable<List<String>> tagsOfVerse(int verseId) =>
      Observable<List<String>>.fromFuture(
          TagRepository.instance.tagsOfVerse(verseId));

  @override
  bool isLast(pos, length) => pos + 1 == length;

  // SINKS

  Future<void> fetchVerses({String query}) async {
    if (_currentDeckController.value != null) {
      List<Verse> verses =
          await verseRepository.filter(currentDeck.id, query: query);
      setVerses(verses);
    }
  }

  Future<void> fetchDecks() async {
    List<Deck> decks = await deckRepository.all();
    setDecks(decks);
  }

  Future<void> fetchCurrentDeck() async {
    int id = prefs.getInt('prefCurrentDeck');
    if (id != null) {
      final deck = await deckRepository.read(id);
      setCurrentDeck(deck);
    }
  }

  Future<void> fetchTags() async {
    if (currentDeck != null) {
      List<Tag> tags =
          await tagRepository.listWithSize(currentDeck.id);
      setTags(tags);
    }
  }

  Future<void> fetchSelectedTags() async {
    if (this.selection != null) {
      List<int> selectedTags =
          await tagRepository.selectedTags(this.selection);
      setSelectedTags(selectedTags);
    }
  }

  Function(List<Deck>) get setDecks =>
      _deckController.sink.add;

  Function(Deck) get setCurrentDeck =>
      _currentDeckController.sink.add;

  Function(List<Tag>) get setTags => _tagController.sink.add;

  Function(List<int>) get setSelectedTags =>
      _selectedTagController.sink.add;

  // ACCESSORS

  Deck get currentDeck => _currentDeckController.value;

  List<Tag> get tags => _tagController.value;

  // EVENTS

  Function(VersesCompanion) get updateVerse => verseRepository.update;

  Function(int) get deleteVerseById => verseRepository.delete;

  @override
  Future<bool> recall(Verse verse) async {
    print('remember verse ${verse.reference}');
    final DateTime now = DateTime.now();
    if(!_isRecalledToday(verse) && currentDeck != null) {
      await _addToScore(verse, now);
    }
    // todo: check preferences for review limit, review frequency
    return verseRepository.update(_recall(verse), timestamp: now.millisecondsSinceEpoch);
  }

  @override
  Future<bool> restart(Verse verse) {
    print('relearn verse ${verse.reference}');
    return verseRepository.update(_restart(verse));
  }

  Future<bool> commit(Verse verse) {
    print('commit verse ${verse.reference}');
    return verseRepository.update(_commit(verse));
  }

  Future<bool> moveToDue(Verse verse) {
    print('make verse due ${verse.reference}');
    return verseRepository.update(_moveToDue(verse));
  }

  Future<bool> moveToNew(Verse verse) {
    print('make verse new ${verse.reference}');
    return verseRepository.update(_moveToNew(verse));
  }

  Future<void> attachTagToSelectedVerses(Tag tag) {
    return tagRepository.attachTag(selection, tag.id);
  }

  Future<void> removeTagFromSelectedVerses(Tag tag) {
    return tagRepository.removeTag(selection, tag.id);
  }

  Future _addToScore(Verse verse, DateTime now) async {
    final daysNow = DateUtil.toDays(now);
    final count = StringUtil.countWords(verse.passage, currentDeck.languagePsg);
    var score = await scoreRepository.read(currentDeck.id, daysNow);
    if(score != null) {
      score.copyWith(timestamp: now.millisecondsSinceEpoch, sum: score.sum + count);
      await scoreRepository.update(score);
    } else {
      score = Score(
          deckId: currentDeck.id,
          day: daysNow,
          sum: count,
          timestamp: now.millisecondsSinceEpoch);
      await scoreRepository.create(score);
    }
  }

  VersesCompanion _recall(Verse v) {
    final DateTime now = DateTime.now();
    int limit = MAX_INT;
    double frequency = 2.0;
    int offset = min(limit, pow(frequency, v.level).round() * MS_PER_DAY);

    /*      {@required this.id,
      @required this.timestamp,
      @required this.deleted,
      @required this.reference,
      this.source,
      this.topic,
      this.image,
      @required this.passage,
      this.committedOn,
      this.recalledOn,
      this.dueOn,
      this.level,
      @required this.deckId});*/

    return VersesCompanion(
        id: Value(v.id),
        recalledOn: Value(now),
        dueOn: Value(DateTime.fromMillisecondsSinceEpoch(now.millisecondsSinceEpoch + offset)),
        level: Value(v.level + 1)
    );
  }

  VersesCompanion _restart(Verse v) {
    final DateTime now = DateTime.now();
    return VersesCompanion(id: Value(v.id), dueOn: Value(now), level: Value(0));
  }

  VersesCompanion _commit(Verse v) {
    final DateTime now = DateTime.now();
    return VersesCompanion(id: Value(v.id), dueOn: Value(now), committedOn: Value(now), level: Value(0));
  }

  VersesCompanion _moveToDue(Verse v) {
    return VersesCompanion(id: Value(v.id), dueOn: Value(DateTime.now()));
  }

  VersesCompanion _moveToNew(Verse v) {
    return VersesCompanion(id: Value(v.id), committedOn: Value(null), dueOn: Value(null), level: Value(null));
  }

  bool _isRecalledToday(Verse v) {
    return v.recalledOn != null &&
        DateUtil.toDate(v.recalledOn).isAtSameMomentAs(DateUtil.today());
  }
}
