import 'package:remem_me/model/verse.dart';
import 'package:rxdart/rxdart.dart';

import 'overview_bloc.dart';
import 'preference_bloc.dart';

/// Business logic for overview and flashcard page
class InverseBloc extends OverviewBloc {
  InverseBloc(Observable<List<Verse>> origin$, ListTab tab, PreferenceBloc prefs) : super(null) {
    setTab(tab);
    origin$.withLatestFrom(prefs.getInt$('inverseLength'), (verses, inverseLength) {
      var result = verses.sublist(0, verses.length);
      result.shuffle();
      result = result.sublist(0, inverseLength);
      setVerses(result);
    }).listen(null);
  }

  FlashcardMode flashcardMode = FlashcardMode.FLIP;
}
