import 'dart:async';

import 'package:remem_me/model/verse.dart';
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

    _subscription2 = _remembered$.withLatestFrom(currentList$, (remembered, List<Verse> verses) {
      var result = verses.sublist(0, verses.length);
      if(remembered != null) {
        result.removeWhere((verse) => verse.id == remembered.id);
      }
      setVerses(result);
      print('Number of verses left: ${result.length}');
    }).listen(null);
  }

  StreamSubscription _subscription1;
  StreamSubscription _subscription2;
  FlashcardMode flashcardMode = FlashcardMode.FLIP;
  final _rememberedController = BehaviorSubject<Verse>();

  @override
  dispose() {
    _rememberedController.close();
    _subscription1.cancel();
    _subscription2.cancel();
    super.dispose();
  }

  @override
  bool isLast(pos, length) => length == 1;

  Observable<Verse> get _remembered$ => _rememberedController.stream;


  @override
  Future<void> fetchVerses({String query}) {
    return null;
  }


  @override
  Future<int> remember(Verse verse) {
    print('inverse remember verse ${verse.reference}');
    _rememberedController.sink.add(verse);
    return null;
  }

  @override
  Future<int> relearn(Verse verse) {
    print('inverse relearn verse ${verse.reference}');
    _rememberedController.sink.add(null);
    return null;
  }

  @override
  Future<int> commit(Verse verse) {
    return null;
  }

  @override
  Future<int> moveToDue(Verse verse) {
    return null;
  }

  @override
  Future<int> moveToNew(Verse verse) {
    return null;
  }

}
