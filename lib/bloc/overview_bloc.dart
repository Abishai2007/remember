import 'dart:async';

import 'package:remem_me/bloc/replication_bloc.dart';
import 'package:remem_me/bloc/verse_task.dart';
import 'package:remem_me/database/database.dart';
import 'package:remem_me/repository/deck_repository.dart';
import 'package:remem_me/repository/score_repository.dart';
import 'package:remem_me/repository/tag_repository.dart';
import 'package:remem_me/repository/verse_repository.dart';
import 'package:remem_me/util/date.dart';
import 'package:remem_me/util/init.dart';
import 'package:remem_me/util/sample_data.dart';
import 'package:remem_me/util/string.dart';
import 'package:rxdart/rxdart.dart';
import 'package:tuple/tuple.dart';

import 'preference_bloc.dart';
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
  final _selectedTagController = BehaviorSubject<List<String>>();
  StreamSubscription _subscription;

  OverviewBloc._constructor(
      this.verseRepository,
      this.deckRepository,
      this.tagRepository,
      this.scoreRepository,
      PreferenceBloc prefs,
      ReplicationBloc replication)
      : super(prefs) {
    print('Creating ${this.toString()} ${this.hashCode}');
    if(replication.state$ != null) {
      _subscription = replication.state$.listen((state) {
        if (state == ReplicationState.UP_TO_DATE) {
          fetchDecks();
          fetchTags();
          fetchVerses();
        }
      });
    }
  }

  factory OverviewBloc(
      VerseRepository verseRepository,
      DeckRepository deckRepository,
      TagRepository tagRepository,
      ScoreRepository scoreRepository,
      PreferenceBloc prefs,
      ReplicationBloc replication) {
    if (_instance == null) {
      _instance = OverviewBloc._constructor(verseRepository, deckRepository,
          tagRepository, scoreRepository, prefs, replication);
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
    if(_subscription != null) {
      _subscription.cancel();
    }
    _deckController.close();
    _currentDeckController.close();
    _tagController.close();
    _selectedTagController.close();
  }

  // STREAMS

  Stream<List<Deck>> get decks$ => _deckController.stream;

  Stream<Deck> get currentDeck$ => _currentDeckController.stream;

  Stream<List<Tuple2<Deck, int>>> get deckInfo$ =>
      Stream.fromFuture(verseRepository.countByDeck()).withLatestFrom(
          decks$,
          (sizes, List<Deck> decks) => decks
              .where((deck) => deck.id != _currentDeckController.value.id)
              .map((deck) => Tuple2(deck, sizes[deck.id] ?? 0))
              .toList());

  Stream<List<Tag>> get tags$ => _tagController.stream;

  Stream<List<String>> get selectedTags$ => _selectedTagController.stream;

  Stream<List<String>> tagsOfVerse(String verseId) =>
      Stream<List<String>>.fromFuture(
          TagRepository.instance.tagsOfVerse(verseId));

  @override
  bool isLast(pos, length) => pos + 1 == length;

  // SINKS

  Future<void> fetchVerses({String query}) async {
    print('bloc.fetchVerses()');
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
    String id = prefs.getString('prefCurrentDeck');
    if (id != null) {
      final deck = await deckRepository.read(id);
      setCurrentDeck(deck);
    }
  }

  Future<void> fetchTags() async {
    if (currentDeck != null) {
      List<Tag> tags = await tagRepository.listWithSize(currentDeck.id);
      setTags(tags);
    }
  }

  Future<void> fetchSelectedTags() async {
    if (this.selection != null) {
      List<String> selectedTags = await tagRepository.selectedTags(this.selection);
      setSelectedTags(selectedTags);
    }
  }

  Function(List<Deck>) get setDecks => _deckController.sink.add;

  Function(Deck) get setCurrentDeck => _currentDeckController.sink.add;

  Function(List<Tag>) get setTags => _tagController.sink.add;

  Function(List<String>) get setSelectedTags => _selectedTagController.sink.add;

  // ACCESSORS

  Deck get currentDeck => _currentDeckController.value;

  List<Tag> get tags => _tagController.value;

  // EVENTS

  Future<bool> Function(Verse) get updateVerse => verseRepository.update;

  Future<String> Function(String) get deleteVerseById => verseRepository.delete;

  @override
  Future<bool> recall(Verse verse) async {
    print('remember verse ${verse.reference}');
    final DateTime now = DateTime.now();
    if (!VerseTask.isRecalledToday(verse) && currentDeck != null) {
      await _addToScore(verse, now);
    }
    // todo: check preferences for review limit, review frequency
    return verseRepository
        .update(VerseTask.recall(verse.copyWith(modified: now.millisecondsSinceEpoch)));
  }

  @override
  Future<bool> restart(Verse verse) {
    print('relearn verse ${verse.reference}');
    return verseRepository.update(VerseTask.restart(verse));
  }

  Future<bool> commit(Verse verse) {
    print('commit verse ${verse.reference}');
    return verseRepository.update(VerseTask.commit(verse));
  }

  Future<bool> moveToDue(Verse verse) {
    print('make verse due ${verse.reference}');
    return verseRepository.update(VerseTask.moveToDue(verse));
  }

  Future<bool> moveToNew(Verse verse) {
    print('make verse new ${verse.reference}');
    return verseRepository.update(VerseTask.moveToNew(verse));
  }

  Future<void> attachTagToSelectedVerses(Tag tag) {
    return tagRepository.attachTags(selection, [tag.id]);
  }

  Future<void> removeTagFromSelectedVerses(Tag tag) {
    return tagRepository.removeTag(selection, tag.id);
  }

  Future _addToScore(Verse verse, DateTime now) async {
    final daysNow = DateUtil.toDays(now);
    final count = StringUtil.countWords(verse.passage, currentDeck.languagePsg);
    var score = await scoreRepository.read(currentDeck.id, daysNow);
    if (score != null) {
      score.copyWith(
          modified: now.millisecondsSinceEpoch, sum: score.sum + count);
      await scoreRepository.update(score);
    } else {
      score = Score(
          deckId: currentDeck.id,
          day: daysNow,
          sum: count,
          modified: now.millisecondsSinceEpoch);
      await scoreRepository.create(score);
    }
  }


}
