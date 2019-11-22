import 'dart:async';

import 'package:remem_me/bloc/preference_bloc.dart';
import 'package:remem_me/model/deck.dart';
import 'package:remem_me/model/label.dart';
import 'package:remem_me/model/score.dart';
import 'package:remem_me/model/verse.dart';
import 'package:remem_me/repository/deck_repository.dart';
import 'package:remem_me/repository/label_repository.dart';
import 'package:remem_me/repository/score_repository.dart';
import 'package:remem_me/repository/verse_repository.dart';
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
  final LabelRepository labelRepository;
  final ScoreRepository scoreRepository;
  final _deckController = BehaviorSubject<List<Deck>>();
  final _currentDeckController = BehaviorSubject<Deck>();
  final _labelController = BehaviorSubject<List<Label>>();
  final _selectedLabelController = BehaviorSubject<List<int>>();

  OverviewBloc._constructor(this.verseRepository, this.deckRepository,
      this.labelRepository, this.scoreRepository, PreferenceBloc prefs)
      : super(prefs) {
    print('Creating ${this.toString()} ${this.hashCode}');
  }

  factory OverviewBloc(
      VerseRepository verseRepository,
      DeckRepository deckRepository,
      LabelRepository labelRepository,
      ScoreRepository scoreRepository,
      PreferenceBloc prefs) {
    if (_instance == null) {
      _instance = OverviewBloc._constructor(verseRepository,
          deckRepository, labelRepository, scoreRepository, prefs);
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
    await fetchLabels();
    fetchVerses();
  }

  @override
  dispose() {
    super.dispose();
    print('Disposing of ${this.toString()} ${this.hashCode}');
    _deckController.close();
    _currentDeckController.close();
    _labelController.close();
    _selectedLabelController.close();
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

  Observable<List<Label>> get labels$ => _labelController.stream;

  Observable<List<int>> get selectedLabels$ => _selectedLabelController.stream;

  Observable<List<String>> labelsOfVerse(int verseId) =>
      Observable<List<String>>.fromFuture(
          LabelRepository.instance.labelsOfVerse(verseId));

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

  Future<void> fetchLabels() async {
    if (currentDeck != null) {
      List<Label> labels =
          await labelRepository.listWithSize(currentDeck.id);
      setLabels(labels);
    }
  }

  Future<void> fetchSelectedLabels() async {
    if (this.selection != null) {
      List<int> selectedLabels =
          await labelRepository.selectedLabels(this.selection);
      setSelectedLabels(selectedLabels);
    }
  }

  Function(List<Deck>) get setDecks =>
      _deckController.sink.add;

  Function(Deck) get setCurrentDeck =>
      _currentDeckController.sink.add;

  Function(List<Label>) get setLabels => _labelController.sink.add;

  Function(List<int>) get setSelectedLabels =>
      _selectedLabelController.sink.add;

  // ACCESSORS

  Deck get currentDeck => _currentDeckController.value;

  List<Label> get labels => _labelController.value;

  // EVENTS

  Function(Verse) get updateVerse => verseRepository.update;

  Function(int) get deleteVerseById => verseRepository.delete;

  @override
  Future<int> remember(Verse verse) async {
    print('remember verse ${verse.reference}');
    final DateTime now = DateTime.now();
    if(!verse.isRecalledToday()) {
      await _addToScore(verse, now);
    }
    // todo: check preferences for review limit, review frequency
    verse.recall();
    await verseRepository.update(verse, timestamp: now.millisecondsSinceEpoch);
    return verse.id;
  }

  @override
  Future<int> relearn(Verse verse) {
    print('relearn verse ${verse.reference}');
    verse.restart();
    return verseRepository.update(verse);
  }

  Future<int> commit(Verse verse) {
    print('commit verse ${verse.reference}');
    verse.commit();
    return verseRepository.update(verse);
  }

  Future<int> moveToDue(Verse verse) {
    print('make verse due ${verse.reference}');
    verse.moveToDue();
    return verseRepository.update(verse);
  }

  Future<int> moveToNew(Verse verse) {
    print('make verse new ${verse.reference}');
    verse.moveToNew();
    return verseRepository.update(verse);
  }

  Future<void> attachLabelToSelectedVerses(Label label) {
    return labelRepository.attachLabel(selection, label.id);
  }

  Future<void> removeLabelFromSelectedVerses(Label label) {
    return labelRepository.removeLabel(selection, label.id);
  }

  Future _addToScore(Verse verse, DateTime now) async {
    final daysNow = DateUtil.toDays(now);
    final count = StringUtil.countWords(verse.passage, currentDeck.languagePsg);
    var score = await scoreRepository.read(currentDeck.id, daysNow);
    if(score != null) {
      score.timestamp = now.millisecondsSinceEpoch;
      score.sum += count;
      await scoreRepository.update(score);
    } else {
      score = Score(currentDeck.id, daysNow, sum: count, timestamp: now.millisecondsSinceEpoch);
      await scoreRepository.create(score);
    }
  }
}
