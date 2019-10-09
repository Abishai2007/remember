import 'dart:async';
import 'dart:math';

import 'package:remem_me/bloc/preference_bloc.dart';
import 'package:remem_me/model/collection.dart';
import 'package:remem_me/model/verse.dart';
import 'package:remem_me/repository/collection_repository.dart';
import 'package:remem_me/repository/verse_repository.dart';
import 'package:remem_me/util/const.dart';
import 'package:remem_me/util/init.dart';
import 'package:remem_me/util/sample_data.dart';
import 'package:rxdart/rxdart.dart';
import 'package:tuple/tuple.dart';

import 'verse_list_bloc.dart';

/// Business logic for overview and flashcard page
class OverviewBloc extends VerseListBloc {
  VerseRepository verseRepository;
  CollectionRepository collectionRepository;
  final _collectionController = BehaviorSubject<List<Collection>>();
  final _currentCollectionController = BehaviorSubject<Collection>();
  final _isCollectionOpenController = BehaviorSubject<bool>();

  OverviewBloc(this.verseRepository, this.collectionRepository,
      PreferenceBloc prefs)
      : super(prefs) {
      init();
  }

  Future<void> init() async {
    int installation = await prefs.getInt('prefInstallationTime');
    if(installation == null) {
      await initializePreferences(prefs);
      await addSampleData();
    }
    flashcardMode = FlashcardMode.SINGLE;
    _isCollectionOpenController.sink.add(false);
    setTab(ListTab.NEW);
    await fetchCollections();
    await fetchCurrentCollection();
    fetchVerses();
  }


  @override
  dispose() {
    super.dispose();
    _collectionController.close();
    _currentCollectionController.close();
    _isCollectionOpenController.close();
  }

  // STREAMS

  Observable<List<Collection>> get collections$ => _collectionController.stream;

  Observable<bool> get isCollectionOpen$ => _isCollectionOpenController.stream;

  Observable<Collection> get currentCollection$ =>
      _currentCollectionController.stream;

  Observable<List<Tuple3<Collection, int, bool>>> get collectionInfo$ =>
      Observable.fromFuture(verseRepository.countByCollection()).withLatestFrom(
          collections$,
              (sizes, List<Collection> collections) =>
              collections
                  .map((collection) =>
                  Tuple3(collection, sizes[collection.id],
                      collection.id == _currentCollectionController.value.id))
                  .toList());

  @override
  bool isLast(pos, length) => pos + 1 == length;

  // SINKS

  Future<void> fetchVerses({String query}) async {
    if(_currentCollectionController.value != null) {
      List<Verse> verses =
      await verseRepository.filter(
          _currentCollectionController.value.id, query: query);
      setVerses(verses);
    }
  }

  Future<void> fetchCollections() async {
    List<Collection> collections = await collectionRepository.all();
    setCollections(collections);
  }

  Future<void> fetchCurrentCollection() async {
    int id = await prefs.getInt('prefCurrentCollection');
    if(id != null) {
      Collection collection = await collectionRepository.read(id);
      setCurrentCollection(collection);
    }
  }

  Function(List<Collection>) get setCollections =>
      _collectionController.sink.add;

  Function(Collection) get setCurrentCollection =>
      _currentCollectionController.sink.add;

  void toggleCollectionOpen() {
    _isCollectionOpenController.sink.add(!_isCollectionOpenController.value);
  }

  Function(Verse) get updateVerse => verseRepository.update;

  Function(int) get deleteVerseById => verseRepository.delete;

  // EVENTS

  @override
  Future<int> remember(Verse verse) {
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
    return verseRepository.update(verse);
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
}
