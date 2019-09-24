import 'package:flutter/cupertino.dart';
import 'package:remem_me/model/verse.dart';
import 'package:remem_me/repository/verse_repository.dart';
import 'package:rxdart/rxdart.dart';
import 'package:rxdart/subjects.dart';

import 'bloc_provider.dart';

/// Business logic for verse edit page
class VerseEditBloc extends BlocBase {
  VerseEditBloc(Verse verse) {
    // SINKS
    reference.addListener(() => _referenceController.sink.add(reference.text));
    source.addListener(() => _sourceController.sink.add(source.text));
    topic.addListener(() => _topicController.sink.add(topic.text));
    passage.addListener(() => _passageController.sink.add(passage.text));

    if (verse != null) {
      _verse = verse;
      reference.text = verse.reference;
      source.text = verse.source;
      topic.text = verse.topic;
      passage.text = verse.passage;
    } else {
      _verse = Verse();
    }
  }

  Verse _verse;
  final _verseRepository = VerseRepository();

  // CONTROLLERS

  final _referenceController = BehaviorSubject<String>();
  final _sourceController = BehaviorSubject<String>();
  final _topicController = BehaviorSubject<String>();
  final _passageController = BehaviorSubject<String>();

  final reference = TextEditingController();
  final source = TextEditingController();
  final topic = TextEditingController();
  final passage = TextEditingController();

  // STREAMS

  Observable<String> get reference$ => _referenceController.stream;
  Observable<String> get source$ => _sourceController.stream;
  Observable<String> get topic$ => _topicController.stream;
  Observable<String> get passage$ => _passageController.stream;

  Stream<Verse> get validVerse$ => Observable.combineLatest4(
      reference$,
      source$,
      topic$,
      passage$,
      (r, s, t, p) {
        _verse.reference = r;
        _verse.source = s;
        _verse.topic = t;
        _verse.passage = p;
        return _verse;
      });

  // EVENTS

  Future<int> save(Verse verse) async {
    if (verse.id != null) {
      return _verseRepository.update(verse);
    } else {
      return _verseRepository.insert(verse);
    }
  }

  @override
  void dispose() {
    _referenceController?.close();
    _sourceController?.close();
    _topicController?.close();
    _passageController?.close();
  }
}
