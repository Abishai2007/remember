import 'dart:async';
import 'dart:math';

import 'package:remem_me/model/verse.dart';
import 'package:remem_me/repository/verse_repository.dart';
import 'package:remem_me/util/const.dart';
import 'package:rxdart/rxdart.dart';
import 'package:tuple/tuple.dart';

import 'bloc_provider.dart';

enum ListTab { NEW, DUE, KNOWN, ALL }

/// Business logic for overview and flashcard page
class OverviewBloc extends BlocBase {
  final _verseController = BehaviorSubject<List<Verse>>();
  final _tabController = BehaviorSubject<ListTab>();
  final _positionController = BehaviorSubject<int>();
  Repository _verseRepository;

  // final _visibleTabs = [ListTab.NEW, ListTab.KNOWN, ListTab.DUE];
  // todo: add listener to update the _visibleTabs when tab preference changes


  OverviewBloc(Repository repository) {
    _verseRepository = repository;
    this.setTab(ListTab.NEW);
    this.setPosition(0);
    fetchVerses();
  }

  @override
  dispose() {
    _verseController.close();
    _tabController.close();
    _positionController.close();
  }

  _filter(List<Verse> verses, ListTab tab) {
    final now = DateTime.now();
    return verses.where((Verse verse) {
      switch(tab) {
        case ListTab.NEW:
          return verse.dueOn == null;
        case ListTab.DUE:
          return verse.dueOn != null && now.isAfter(verse.dueOn);
        case ListTab.KNOWN:
          return verse.dueOn != null && verse.dueOn.isAfter(now);
        default:
          return true;
      }
    }).toList();
  }

  // STREAMS

  Observable<int> get position$ => _positionController.stream;

  Observable<ListTab> get tab$ => _tabController.stream;

  Observable<List<Verse>> get listAll$ => _verseController.stream;

  Observable<List<Verse>> get currentList$ => tab$.switchMap((tab) {
        print('Tab Event received $tab');
        return listAll$
            .map((List<Verse> verses) => _filter(verses, tab));
      });

  Observable<List<Verse>> list$(ListTab tab) => listAll$
      .map((List<Verse> verses) => _filter(verses, tab));


  /// the current verse and its position in the current list
  Observable<Tuple3<Verse, int, ListTab>> get currentVerse$ =>
      Observable.combineLatest3(currentList$, position$, tab$,
          (List<Verse> list, int pos, ListTab tab) {
        return Tuple3<Verse, int, ListTab>(list[pos], pos, tab);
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

  Function(int) get deleteVerseById => _verseRepository.deleteVerse;

  // EVENTS

  Future<int> commit(Verse verse) {
    print('commit verse ${verse.reference}');
    verse.committedOn = DateTime.now();
    verse.dueOn = verse.committedOn;
    verse.level = 0;
    return _verseRepository.updateVerse(verse);
  }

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
    return _verseRepository.updateVerse(verse);
  }

  Future<int> relearn(Verse verse) {
    print('relearn verse ${verse.reference}');
    final DateTime now = DateTime.now();
    verse.reviewedOn = now;
    verse.dueOn = now;
    verse.level = 0;
    return _verseRepository.updateVerse(verse);
  }

  Future<int> moveToDue(Verse verse) {
    print('make verse due ${verse.reference}');
    verse.dueOn = DateTime.now();
    return _verseRepository.updateVerse(verse);
  }

  Future<int> moveToNew(Verse verse) {
    print('make verse new ${verse.reference}');
    verse.committedOn = null;
    verse.dueOn = null;
    verse.reviewedOn = null;
    verse.level = null;
    return _verseRepository.updateVerse(verse);
  }
}
