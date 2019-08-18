import 'dart:async';

import 'package:remem_me/model/verse.dart';
import 'package:remem_me/repository/verse_repository.dart';
import 'package:rxdart/rxdart.dart';

import 'bloc_provider.dart';

class OverviewBloc extends BlocBase {
  final _verseRepository = VerseRepository();
  final _verseController = PublishSubject<List<Verse>>();



  OverviewBloc() {
    fetchVerses();
  }

  Observable<List<Verse>> get verseList$ => _verseController.stream;

  Future<void> fetchVerses({String query}) async {
    List<Verse> verses = await _verseRepository.getAllVerses(query: query);
    _verseController.sink.add(verses);
  }

  Function(Verse) get addVerse => _verseRepository.insertVerse;
  Function(Verse) get updateVerse => _verseRepository.updateVerse;
  Function(int) get deleteVerseById => _verseRepository.deleteVerseById;

  @override
  dispose() {
    _verseController.close();
  }

}