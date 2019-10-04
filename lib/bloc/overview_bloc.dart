import 'dart:async';
import 'dart:math';

import 'package:remem_me/bloc/preference_bloc.dart';
import 'package:remem_me/model/verse.dart';
import 'package:remem_me/repository/verse_repository.dart';
import 'package:remem_me/util/const.dart';
import 'package:remem_me/util/date.dart';
import 'package:remem_me/util/sample_data.dart';
import 'package:rxdart/rxdart.dart';
import 'package:tuple/tuple.dart';

import 'bloc_provider.dart';

enum ListTab { NEW, DUE, KNOWN, ALL }
enum FlashcardMode { SINGLE, FLIP }

/// Business logic for overview and flashcard page
class OverviewBloc extends BlocBase {
  final _verseController = BehaviorSubject<List<Verse>>();
  final _tabController = BehaviorSubject<ListTab>();
  final _positionController = BehaviorSubject<int>();
  FlashcardMode flashcardMode = FlashcardMode.SINGLE;
  VerseRepository repository;
  PreferenceBloc prefs;

  // final _visibleTabs = [ListTab.NEW, ListTab.KNOWN, ListTab.DUE];
  // todo: add listener to update the _visibleTabs when tab preference changes

  OverviewBloc(this.repository, this.prefs) {
    setPosition(0);
    if (repository != null) {
      setTab(ListTab.NEW);
      repository.isEmpty().then(addSampleData).then((_) => fetchVerses()); // for development only
      // fetchVerses();  // for production
    }
  }

  @override
  dispose() {
    _verseController.close();
    _tabController.close();
    _positionController.close();
  }

  List<Verse> _filter(List<Verse> verses, ListTab tab) {
    return verses.where((Verse verse) {
      switch (tab) {
        case ListTab.NEW:
          return verse.dueOn == null;
        case ListTab.DUE:
          return verse.dueOn != null && !FromToday.isFuture(verse.dueOn);
        case ListTab.KNOWN:
          return verse.dueOn != null && FromToday.isFuture(verse.dueOn);
        default:
          return true;
      }
    }).toList();
  }

  // STREAMS

  Observable<int> get position$ => _positionController.stream;

  // _positionController.stream.startWith(0) would create new observable instance
  // -> initialize streams in constructor

  Observable<ListTab> get tab$ => _tabController.stream;

  Observable<List<Verse>> get _listAll$ => _verseController.stream;

  Observable<List<Verse>> get currentList$ => tab$.switchMap((tab) {
        print('Tab Event received $tab');
        return _listAll$.map((List<Verse> verses) => _filter(verses, tab));
      });

  Observable<List<Verse>> list$(ListTab tab) =>
      _listAll$.map((List<Verse> verses) => _filter(verses, tab));

  Observable<Map<ListTab, int>> get count$ => Observable.combineLatest4(
      list$(ListTab.NEW),
      list$(ListTab.DUE),
      list$(ListTab.KNOWN),
      list$(ListTab.ALL),
      (n, d, k, a) => {
            ListTab.NEW: n.length as int,
            ListTab.DUE: d.length as int,
            ListTab.KNOWN: k.length as int,
            ListTab.ALL: a.length as int
          });

  /// the current verse and its position in the current list
  Observable<Tuple4<Verse, int, ListTab, bool>> get currentVerse$ =>
      Observable.combineLatest3(currentList$, position$, tab$,
          (List<Verse> list, int pos, ListTab tab) {
        return Tuple4<Verse, int, ListTab, bool>(
            list[pos], pos, tab, isLast(pos, list.length));
      });

  bool isLast(pos, length) => pos + 1 == length;

  // SINKS

  Future<void> fetchVerses({String query}) async {
    int collectionId = await prefs.getInt('prefCurrentCollection');
    List<Verse> verses = await repository.filter(collectionId, query: query);
    setVerses(verses);
  }

  Function(List<Verse>) get setVerses => _verseController.sink.add;

  Function(int) get setPosition => _positionController.sink.add;

  Function(ListTab) get setTab => _tabController.sink.add;

  Function(Verse) get updateVerse => repository.update;

  Function(int) get deleteVerseById => repository.delete;

  void nextPosition() {
    var nextPos = ++_positionController.value % _verseController.value.length;
    print('Next position: $nextPos');
    _positionController.sink.add(nextPos);
  }

  // EVENTS

  Future<int> commit(Verse verse) {
    print('commit verse ${verse.reference}');
    verse.committedOn = DateTime.now();
    verse.dueOn = verse.committedOn;
    verse.level = 0;
    return repository.update(verse);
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
    return repository.update(verse);
  }

  Future<int> relearn(Verse verse) {
    print('relearn verse ${verse.reference}');
    final DateTime now = DateTime.now();
    verse.reviewedOn = now;
    verse.dueOn = now;
    verse.level = 0;
    return repository.update(verse);
  }

  Future<int> moveToDue(Verse verse) {
    print('make verse due ${verse.reference}');
    verse.dueOn = DateTime.now();
    return repository.update(verse);
  }

  Future<int> moveToNew(Verse verse) {
    print('make verse new ${verse.reference}');
    verse.committedOn = null;
    verse.dueOn = null;
    verse.reviewedOn = null;
    verse.level = null;
    return repository.update(verse);
  }


}
