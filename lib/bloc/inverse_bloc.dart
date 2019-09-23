import 'package:remem_me/model/verse.dart';
import 'package:rxdart/rxdart.dart';
import 'package:tuple/tuple.dart';

import 'overview_bloc.dart';

/// Business logic for overview and flashcard page
class InverseBloc extends OverviewBloc {
  InverseBloc(Observable<List<Verse>> origin$, ListTab tab) : super(null) {
    setTab(tab);
    origin$.listen((verses) {
      _verseController.sink.add(verses);
    });
  }

  final _verseController = BehaviorSubject<List<Verse>>();
  FlashcardMode flashcardMode = FlashcardMode.INVERSE;


  @override
  dispose() {
    super.dispose();
    _verseController.close();
  }

  @override
  Observable<List<Verse>> get currentList$ => _verseController.stream;

}
