import 'dart:async';

import 'package:remem_me/model/verse.dart';
import 'package:remem_me/repository/verse_repository.dart';
import 'package:rxdart/rxdart.dart';
import 'package:tuple/tuple.dart';

import 'bloc_provider.dart';

enum ListTab { NEW, DUE, KNOWN, ALL }

/// Business logic for overview and flashcard page
class OverviewBloc extends BlocBase {
  final _verseRepository = VerseRepository();
  final _verseController = BehaviorSubject<List<Verse>>();
  final _tabController = BehaviorSubject<ListTab>();
  final _positionController = BehaviorSubject<int>();
  // final _visibleTabs = [ListTab.NEW, ListTab.KNOWN, ListTab.DUE];
  // todo: add listener to update the _visibleTabs when tab preference changes
  final _filter = {
    ListTab.NEW: (Verse verse) => verse.committedOn == null,
    ListTab.DUE: (Verse verse) => verse.committedOn != null
  };

  OverviewBloc({ListTab tab = ListTab.NEW, int position = 0}) {
    fetchVerses();
    this.setTab(tab);
    this.setPosition(position);
  }

  @override
  dispose() {
    _verseController.close();
    _tabController.close();
    _positionController.close();
  }

  // STREAMS

  Observable<int> get position$ => _positionController.stream;

  Observable<ListTab> get tab$ => _tabController.stream;

  Observable<List<Verse>> get listAll$ => _verseController.stream;

  Observable<List<Verse>> get currentList$ => tab$.switchMap((tab) {
        print('Tab Event received $tab');
        return listAll$
            .map((List<Verse> verses) => verses.where(_filter[tab]).toList());
      });

  Observable<List<Verse>> get listNew$ => listAll$
      .map((List<Verse> verses) => verses.where(_filter[ListTab.NEW]).toList());

  Observable<List<Verse>> get listDue$ => listAll$
      .map((List<Verse> verses) => verses.where(_filter[ListTab.DUE]).toList());

  /// the current verse and its position in the current list
  Observable<Tuple2<Verse, int>> get currentVerse$ =>
      Observable.combineLatest2(currentList$, position$,
          (List<Verse> list, int pos) {
        return Tuple2<Verse, int>(list[pos], pos);
      });

  // SINKS

  Future<void> fetchVerses({String query}) async {
    List<Verse> verses = await _verseRepository.getAllVerses(query: query);
    _verseController.sink.add(verses);
  }

  Function(int) get setPosition => _positionController.sink.add;

  void setTab(ListTab tab) {
    _tabController.sink.add(tab);
    print('Tab sunk $tab');
  }

  Function(Verse) get updateVerse => _verseRepository.updateVerse;

  Function(int) get deleteVerseById => _verseRepository.deleteVerseById;

  // EVENTS

  void commit(Verse verse) {
    print('commit verse ${verse.reference}');
    verse.committedOn = DateTime.now();
    _verseRepository.updateVerse(verse);
  }

  void remember(Verse verse) {
    print('remember verse ${verse.reference}');
  }

  void relearn(Verse verse) {
    print('relearn verse ${verse.reference}');
  }

  void moveToDue(Verse verse) {
    print('make verse due ${verse.reference}');
  }

  void moveToNew(Verse verse) {
    print('make verse new ${verse.reference}');
    verse.committedOn = null;
    _verseRepository.updateVerse(verse);
  }
}
