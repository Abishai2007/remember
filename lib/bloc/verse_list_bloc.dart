import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:remem_me/database/database.dart';
import 'package:remem_me/util/date.dart';
import 'package:rxdart/rxdart.dart';
import 'package:tuple/tuple.dart';

import 'preference_bloc.dart';

enum ListTab { NEW, DUE, KNOWN, ALL }
enum FlashcardMode { SINGLE, FLIP }
enum ListOrder { ALPHABETICAL, BIBLICAL, TOPICAL, CHRONOLOGICAL, GRADUAL, RANDOM }

/// Business logic for overview and flashcard page
abstract class VerseListBloc {
  VerseListBloc(this.prefs) {
    setPosition(0);
  }

  final _verseController = BehaviorSubject<List<Verse>>();
  final _tabController = BehaviorSubject<ListTab>();
  final _positionController = BehaviorSubject<int>();
  final _selectionController = BehaviorSubject<List<String>>();
  final _flipController = BehaviorSubject<bool>();
  final PreferenceBloc prefs;
  FlashcardMode flashcardMode = FlashcardMode.SINGLE;
  final _listCache = Map<ListTab, Stream<List<Verse>>>();

  // final _visibleTabs = [ListTab.NEW, ListTab.KNOWN, ListTab.DUE];
  // todo: add listener to update the _visibleTabs when tab preference changes

  dispose() {
    _verseController.close();
    _tabController.close();
    _positionController.close();
    _selectionController.close();
    _flipController.close();
  }

  List<Verse> _filter(List<Verse> verses, ListTab tab) {
    final list = verses.where((Verse verse) {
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
    _sort(list, tab);
    return list;
  }

  void _sort(List<Verse> verses, ListTab tab) {
    final order = prefs.getOrder(tab);
    switch(order) {
      case ListOrder.TOPICAL:
        verses.sort((a, b) => a.topic.compareTo(b.topic));
        break;
      case ListOrder.ALPHABETICAL:
      default:
        verses.sort((a, b) => a.reference.compareTo(b.reference));
    }
  }

  // STREAMS

  Stream<int> get position$ => _positionController.stream;

  // _positionController.stream.startWith(0) would create new observable instance
  // -> initialize streams in constructor

  Stream<ListTab> get tab$ => _tabController.stream;

  Stream<List<Verse>> get _listAll$ => _verseController.stream;

  Stream<List<Verse>> get currentList$ => tab$.switchMap((tab) {
        print('Tab Event received $tab');
        return list$(tab);
        //return _listAll$.map((List<Verse> verses) => _filter(verses, tab));
      });

  Stream<List<Verse>> list$(ListTab tab) {
    if (!_listCache.containsKey(tab)) {
      _listCache[tab] = _listAll$.map((List<Verse> verses) => _filter(verses, tab)).shareReplay(maxSize: 1);
    }
    return _listCache[tab];
  }

  Stream<Map<ListTab, int>> get count$ => Rx.combineLatest4(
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
  Stream<Tuple4<Verse, int, ListTab, int>> get currentVerse$ =>
      Rx.combineLatest3(currentList$, position$, tab$,
          (List<Verse> list, int pos, ListTab tab) {
        return Tuple4<Verse, int, ListTab, int>(
            list[pos], pos, tab, list.length);
      });

  Stream<List<String>> get selection$ => _selectionController.stream;

  Stream<bool> get flip$ => _flipController.stream;

  bool isLast(pos, length);

  // SINKS

  Future<void> loadVerses({String query});

  Function(List<Verse>) get setVerses => _verseController.sink.add;

  Function(int) get setPosition => _positionController.sink.add;

  setTab(ListTab tab) {
    print('Set tab ${tab.toString()} on ${this.toString()}) ${this.hashCode}');
    _tabController.sink.add(tab);
    setSelection([]);
  }

  void nextPosition() {
    var nextPos = ++_positionController.value % _verseController.value.length;
    print('Next position: $nextPos');
    _positionController.sink.add(nextPos);
  }

  Function(List<String>) get setSelection => _selectionController.sink.add;

  void setFlip(bool isFront) {
    _flipController.sink.add(isFront);
  }

  void toggleSelected(String id) {
    final next = [...selection];
    if (!next.remove(id)) {
      next.add(id);
    }
    setSelection(next);
  }

  // ACCESSORS

  List<String> get selection => _selectionController.value;

  // EVENTS

  Future<bool> recall(Verse verse);

  Future<bool> restart(Verse verse);

  Future<bool> commit(Verse verse);

  Future<bool> moveToDue(Verse verse);

  Future<bool> moveToNew(Verse verse);

  Color levelColor(int level) {
    return level == null
        ? Colors.transparent
        : Colors.primaries[(3 - level) % (Colors.primaries.length - 2)][900];
    // all colours except brown and blue grey
  }
}
