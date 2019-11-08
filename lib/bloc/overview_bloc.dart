import 'dart:async';
import 'dart:math';

import 'package:remem_me/bloc/preference_bloc.dart';
import 'package:remem_me/model/collection.dart';
import 'package:remem_me/model/label.dart';
import 'package:remem_me/model/score.dart';
import 'package:remem_me/model/verse.dart';
import 'package:remem_me/repository/collection_repository.dart';
import 'package:remem_me/repository/label_repository.dart';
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
  final CollectionRepository collectionRepository;
  final LabelRepository labelRepository;
  final ScoreRepository scoreRepository;
  final _collectionController = BehaviorSubject<List<Collection>>();
  final _currentCollectionController = BehaviorSubject<Collection>();
  final _labelController = BehaviorSubject<List<Label>>();
  final _selectedLabelController = BehaviorSubject<List<int>>();

  OverviewBloc._constructor(this.verseRepository, this.collectionRepository,
      this.labelRepository, this.scoreRepository, PreferenceBloc prefs)
      : super(prefs) {
    print('Creating ${this.toString()} ${this.hashCode}');
  }

  factory OverviewBloc(
      VerseRepository verseRepository,
      CollectionRepository collectionRepository,
      LabelRepository labelRepository,
      ScoreRepository scoreRepository,
      PreferenceBloc prefs) {
    if (_instance == null) {
      _instance = OverviewBloc._constructor(verseRepository,
          collectionRepository, labelRepository, scoreRepository, prefs);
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
    await fetchCollections();
    await fetchCurrentCollection();
    await fetchLabels();
    fetchVerses();
  }

  @override
  dispose() {
    super.dispose();
    print('Disposing of ${this.toString()} ${this.hashCode}');
    _collectionController.close();
    _currentCollectionController.close();
    _labelController.close();
    _selectedLabelController.close();
  }

  // STREAMS

  Observable<List<Collection>> get collections$ => _collectionController.stream;

  Observable<Collection> get currentCollection$ =>
      _currentCollectionController.stream;

  Observable<List<Tuple2<Collection, int>>> get collectionInfo$ =>
      Observable.fromFuture(verseRepository.countByCollection()).withLatestFrom(
          collections$,
          (sizes, List<Collection> collections) => collections
              .where((collection) =>
                  collection.id != _currentCollectionController.value.id)
              .map(
                  (collection) => Tuple2(collection, sizes[collection.id] ?? 0))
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
    if (_currentCollectionController.value != null) {
      List<Verse> verses =
          await verseRepository.filter(currentCollection.id, query: query);
      setVerses(verses);
    }
  }

  Future<void> fetchCollections() async {
    List<Collection> collections = await collectionRepository.all();
    setCollections(collections);
  }

  Future<void> fetchCurrentCollection() async {
    int id = prefs.getInt('prefCurrentCollection');
    if (id != null) {
      final collection = await collectionRepository.read(id);
      setCurrentCollection(collection);
    }
  }

  Future<void> fetchLabels() async {
    if (currentCollection != null) {
      List<Label> labels =
          await labelRepository.listWithSize(currentCollection.id);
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

  Function(List<Collection>) get setCollections =>
      _collectionController.sink.add;

  Function(Collection) get setCurrentCollection =>
      _currentCollectionController.sink.add;

  Function(List<Label>) get setLabels => _labelController.sink.add;

  Function(List<int>) get setSelectedLabels =>
      _selectedLabelController.sink.add;

  // ACCESSORS

  Collection get currentCollection => _currentCollectionController.value;

  List<Label> get labels => _labelController.value;

  // EVENTS

  Function(Verse) get updateVerse => verseRepository.update;

  Function(int) get deleteVerseById => verseRepository.delete;

  @override
  Future<int> remember(Verse verse) async {
    print('remember verse ${verse.reference}');

    // todo: check preferences for review limit, review frequency
    final DateTime now = DateTime.now();
    int limit = MAX_INT;
    double frequency = 2.0;
    int offset = min(limit, pow(frequency, verse.level).round() * MS_PER_DAY);
    verse.reviewedOn = now;
    verse.dueOn = DateTime.fromMillisecondsSinceEpoch(
        now.millisecondsSinceEpoch + offset);
    verse.level++;
    await verseRepository.update(verse, timestamp: now.millisecondsSinceEpoch);

    // todo: extract method
    final daysNow = DateUtil.toDays(now);
    final count = StringUtil.countWords(verse.passage, currentCollection.languagePsg);
    var score = await scoreRepository.read(currentCollection.id, daysNow);
    if(score != null) {
      score.timestamp = now.millisecondsSinceEpoch;
      score.count = count;
      await scoreRepository.update(score);
    } else {
      score = Score(currentCollection.id, daysNow, count: count, timestamp: now.millisecondsSinceEpoch);
    }

    return verse.id;
  }

  @override
  Future<int> relearn(Verse verse) {
    print('relearn verse ${verse.reference}');
    final DateTime now = DateTime.now();
    verse.reviewedOn = now;
    verse.dueOn = now;
    verse.level = 0;
    return verseRepository.update(verse);
  }

  Future<int> commit(Verse verse) {
    print('commit verse ${verse.reference}');
    verse.committedOn = DateTime.now();
    verse.dueOn = verse.committedOn;
    verse.level = 0;
    return verseRepository.update(verse);
  }

  Future<int> moveToDue(Verse verse) {
    print('make verse due ${verse.reference}');
    verse.dueOn = DateTime.now();
    return verseRepository.update(verse);
  }

  Future<int> moveToNew(Verse verse) {
    print('make verse new ${verse.reference}');
    verse.committedOn = null;
    verse.dueOn = null;
    verse.reviewedOn = null;
    verse.level = null;
    return verseRepository.update(verse);
  }

  Future<void> attachLabelToSelectedVerses(Label label) {
    return labelRepository.attachLabel(selection, label.id);
  }

  Future<void> removeLabelFromSelectedVerses(Label label) {
    return labelRepository.removeLabel(selection, label.id);
  }
}
