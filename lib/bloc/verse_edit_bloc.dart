import 'package:rxdart/rxdart.dart';
import 'package:rxdart/subjects.dart';

import 'bloc_provider.dart';

class VerseEditBloc extends BlocBase {
  final _referenceController = PublishSubject<String>();
  final _sourceController = PublishSubject<String>();
  final _topicController = PublishSubject<String>();
  final _passageController = PublishSubject<String>();


  Observable<String> get reference$ => _referenceController.stream;
  Observable<String> get source$ => _sourceController.stream;
  Observable<String> get topic$ => _topicController.stream;
  Observable<String> get passage$ => _passageController.stream;


  Function(String) get onReferenceChanged => _referenceController.sink.add;
  Function(String) get onSourceChanged => _sourceController.sink.add;
  Function(String) get onTopicChanged => _topicController.sink.add;
  Function(String) get onPassageChanged => _passageController.sink.add;


  Stream<bool> get verseValid => Observable.combineLatest4(
      reference$, source$, topic$, passage$, (r, s, t, p) => true);

  @override
  void dispose() {
    _referenceController?.close();
    _sourceController?.close();
    _topicController?.close();
    _passageController?.close();
  }
}
