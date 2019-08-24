import 'dart:async';
import 'dart:io';

import 'package:remem_me/model/verse.dart';
import 'package:remem_me/repository/verse_repository.dart';
import 'package:rxdart/rxdart.dart';

import 'bloc_provider.dart';


/// Business logic for overview and flashcard page
class OverviewBloc extends BlocBase {
  final _verseRepository = VerseRepository();
  final _verseController = PublishSubject<List<Verse>>();
  final _positionController = BehaviorSubject<int>();

  OverviewBloc({int position}) {
    fetchVerses();
    if(position != null) {
      setPosition(position);
    }
  }

  Observable<List<Verse>> get verseList$ => _verseController.stream;

  Observable<int> get position$ => _positionController.stream;

  Observable<Verse> get currentVerse$ => Observable.combineLatest2(verseList$, position$, (List<Verse> list, int pos) {
        return list[pos];
      });

  Future<void> fetchVerses({String query}) async {
    List<Verse> verses = await _verseRepository.getAllVerses(query: query);
    _verseController.sink.add(verses);
  }

  Function(int) get setPosition => _positionController.sink.add;

  Function(Verse) get updateVerse => _verseRepository.updateVerse;

  Function(int) get deleteVerseById => _verseRepository.deleteVerseById;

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
  }



  @override
  dispose() {
    _verseController.close();
    _positionController.close();
  }
}
