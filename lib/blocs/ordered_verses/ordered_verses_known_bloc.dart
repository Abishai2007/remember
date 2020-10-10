import 'package:meta/meta.dart';
import 'package:remem_me/blocs/ordered_verses/ordered_verses.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/verse_service.dart';
import 'package:verses_repository_core/verses_repository_core.dart';

import '../blocs.dart';

class OrderedVersesKnownBloc extends OrderedVersesBloc {
  OrderedVersesKnownBloc({@required filteredBloc})
      : super(
            filteredBloc: filteredBloc,
            initialState: _initialState(filteredBloc.state));

  @override
  mapVersesToBox(List<Verse> verses, VerseOrder order) {
    return VerseService().mapVersesToBoxKnown(verses, order);
  }

  static OrderedVersesState _initialState(FilteredVersesState filteredState) {
    if (filteredState is FilteredVersesLoadSuccess) {
      return OrderSuccess(
          VerseOrder.ALPHABET,
          VerseService().mapVersesToBoxKnown(
              filteredState.filteredVerses, VerseOrder.ALPHABET));
    } else {
      return OrderInProgress();
    }
  }
}
