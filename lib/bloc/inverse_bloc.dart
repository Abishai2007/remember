import 'dart:async';

import 'package:remem_me/database/database.dart';
import 'package:rxdart/rxdart.dart';

import 'preference_bloc.dart';
import 'verse_list_bloc.dart';

/// Business logic for overview and flashcard page
class InverseBloc extends VerseListBloc {
  InverseBloc(Observable<List<Verse>> origin$, ListTab tab, PreferenceBloc prefs) : super(prefs) {
    setTab(tab);
    _subscription1 = origin$.withLatestFrom(prefs.getInt$('prefInverseLength'), (verses, prefLength) {
      var result = verses.sublist(0, verses.length);
      result.shuffle();
      if(result.length > prefLength) {
        result = result.sublist(0, prefLength);
      }
      setVerses(result);
    }).listen(null);

    _subscription2 = _recalled$.withLatestFrom(currentList$, (recalled, List<Verse> verses) {
      var result = verses.sublist(0, verses.length);
      if(recalled != null) {
        result.removeWhere((verse) => verse.id == recalled.id);
      }
      setVerses(result);
      print('Number of verses left: ${result.length}');
    }).listen(null);
  }

  StreamSubscription _subscription1;
  StreamSubscription _subscription2;
  FlashcardMode flashcardMode = FlashcardMode.FLIP;
  final _recalledController = BehaviorSubject<Verse>();

  @override
  dispose() {
    _recalledController.close();
    _subscription1.cancel();
    _subscription2.cancel();
    super.dispose();
  }

  @override
  bool isLast(pos, length) => length == 1;

  Observable<Verse> get _recalled$ => _recalledController.stream;


  @override
  Future<void> fetchVerses({String query}) {
    return null;
  }


  @override
  Future<bool> recall(Verse verse) {
    print('inverse recall verse ${verse.reference}');
    _recalledController.sink.add(verse);
    return Future.value(true);
  }

  @override
  Future<bool> restart(Verse verse) {
    print('inverse restart verse ${verse.reference}');
    _recalledController.sink.add(null);
    return Future.value(true);
  }

  @override
  Future<bool> commit(Verse verse) {
    return Future.value(true);
  }

  @override
  Future<bool> moveToDue(Verse verse) {
    return Future.value(true);
  }

  @override
  Future<bool> moveToNew(Verse verse) {
    return Future.value(true);
  }

}
