import 'dart:async';

import 'package:remem_me/model/verse.dart';
import 'package:remem_me/repository/verse_repository.dart';

class VerseBloc {
  //Get instance of the Repository
  final _verseRepository = VerseRepository();

  //Stream controller is the 'Admin' that manages
  //the state of our stream of data like adding
  //new data, change the state of the stream
  //and broadcast it to observers/subscribers
  final _verseController = StreamController<List<Verse>>.broadcast();

  get verses => _verseController.stream;

  VerseBloc() {
    getVerses();
  }

  getVerses({String query}) async {
    //sink is a way of adding data reactively to the stream
    //by registering a new event
    _verseController.sink.add(await _verseRepository.getAllVerses(query: query));
  }

  addVerse(Verse verse) async {
    await _verseRepository.insertVerse(verse);
    getVerses();
  }

  updateVerse(Verse verse) async {
    await _verseRepository.updateVerse(verse);
    getVerses();
  }

  deleteVerseById(int id) async {
    _verseRepository.deleteVerseById(id);
    getVerses();
  }

  dispose() {
    _verseController.close();
  }
}