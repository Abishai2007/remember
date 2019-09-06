import 'package:remem_me/model/verse.dart';
import 'package:remem_me/repository/verse_repository.dart';
import 'package:rxdart/rxdart.dart';
import 'package:rxdart/subjects.dart';

import 'bloc_provider.dart';

/// Business logic for verse edit page
class VerseEditBloc extends BlocBase {
  VerseEditBloc({ Verse verse }) {
    if(verse != null) {
      onReferenceChanged(verse.reference);
      onSourceChanged(verse.source);
      onTopicChanged(verse.topic);
      onPassageChanged(verse.passage);
    }
  }

  final _verseRepository = VerseRepository();


  // CONTROLLERS

  final _referenceController = PublishSubject<String>();
  final _sourceController = PublishSubject<String>();
  final _topicController = PublishSubject<String>();
  final _passageController = PublishSubject<String>();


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
          (r, s, t, p) => Verse(reference: r, source: s, topic: t, passage: p));


  // SINKS

  Function(String) get onReferenceChanged => _referenceController.sink.add;

  Function(String) get onSourceChanged => _sourceController.sink.add;

  Function(String) get onTopicChanged => _topicController.sink.add;

  Function(String) get onPassageChanged => _passageController.sink.add;


  // EVENTS

  Function(Verse) get save => _verseRepository.insert;

  @override
  void dispose() {
    _referenceController?.close();
    _sourceController?.close();
    _topicController?.close();
    _passageController?.close();
  }
}
