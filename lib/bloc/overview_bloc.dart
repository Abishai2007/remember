import 'dart:async';
import 'dart:math';

import 'package:remem_me/bloc/preference_bloc.dart';
import 'package:remem_me/model/collection.dart';
import 'package:remem_me/model/verse.dart';
import 'package:remem_me/repository/collection_repository.dart';
import 'package:remem_me/repository/verse_repository.dart';
import 'package:remem_me/util/const.dart';
import 'package:remem_me/util/sample_data.dart';
import 'package:rxdart/rxdart.dart';
import 'package:tuple/tuple.dart';

import 'verse_list_bloc.dart';

/// Business logic for overview and flashcard page
class OverviewBloc extends VerseListBloc {
  VerseRepository verseRepository;
  CollectionRepository collectionRepository;
  final _collectionController = BehaviorSubject<List<Collection>>();
  final _collectionIdController = BehaviorSubject<int>();

  OverviewBloc(
      this.verseRepository, this.collectionRepository, PreferenceBloc prefs)
      : super(prefs) {
    flashcardMode = FlashcardMode.SINGLE;
    fetchCollections();
    if (verseRepository != null) {
      setTab(ListTab.NEW);
      verseRepository
          .isEmpty()
          .then(addSampleData)
          .then((_) => fetchVerses()); // for development only
      // fetchVerses();  // for production
    }
  }

  @override
  dispose() {
    super.dispose();
    _collectionController.close();
    _collectionIdController.close();
  }

  // STREAMS

  Observable<List<Collection>> get collections$ => _collectionController.stream;

  Observable<Collection> get currentCollection$ =>
      _collectionIdController.stream.withLatestFrom(
          collections$,
          (id, List<Collection> collections) =>
              collections.firstWhere((coll) => coll.id == id));

  Observable<List<Tuple3<Collection, int, bool>>> get collectionInfo$ =>
      Observable.fromFuture(verseRepository.countByCollection()).withLatestFrom(
          collections$,
          (sizes, List<Collection> collections) => collections
              .map((collection) => Tuple3(collection, sizes[collection.id],
                  collection.id == _collectionIdController.value))
              .toList());

  @override
  bool isLast(pos, length) => pos + 1 == length;

  // SINKS

  Future<void> fetchVerses({String query}) async {
    int collectionId = await prefs.getInt('prefCurrentCollection');
    _collectionIdController.sink.add(collectionId);
    List<Verse> verses =
        await verseRepository.filter(collectionId, query: query);
    setVerses(verses);
  }

  Future<void> fetchCollections() async {
    List<Collection> collections = await collectionRepository.all();
    setCollections(collections);
  }

  Function(List<Collection>) get setCollections =>
      _collectionController.sink.add;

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
