import 'package:meta/meta.dart';
import 'package:remem_me/blocs/ordered_verses/ordered_verses.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/verse_service.dart';

import '../blocs.dart';


class OrderedVersesNewBloc extends OrderedVersesBloc {
  final Box box = Box.NEW;

  OrderedVersesNewBloc({@required filteredBloc})
      : super(filteredBloc: filteredBloc, initialState: _initialState(filteredBloc.state));


  @override
  mapVersesToBox(List<Verse> verses, VerseOrder order) {
    return VerseService().mapVersesToBoxNew(verses, order);
  }


  static OrderedVersesState _initialState(FilteredVersesState filteredState) {
    if (filteredState is FilteredVersesLoadSuccess) {
      return OrderSuccess(VerseOrder
          .ALPHABET, VerseService().mapVersesToBoxNew(filteredState.filteredVerses, VerseOrder.ALPHABET));
    } else {
      return OrderInProgress();
    }
  }
}
