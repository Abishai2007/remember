import 'package:meta/meta.dart';
import 'package:remem_me/blocs/ordered_verses/ordered_verses.dart';
import 'package:remem_me/models/models.dart';
import 'package:verses_repository_core/verses_repository_core.dart';

import '../blocs.dart';

class OrderedVersesDueBloc extends OrderedVersesBloc {

  OrderedVersesDueBloc({@required filteredBloc})
      : super(filteredBloc: filteredBloc, initialState: _initialState(filteredBloc.state));


  @override
  mapVersesToBox(List<Verse> verses, VerseOrder order) {
    return _mapVersesToBoxDue(verses, order);
  }


  static OrderedVersesState _initialState(FilteredVersesState filteredState) {
    if (filteredState is FilteredVersesLoadSuccess) {
      return OrderSuccess(VerseOrder
          .ALPHABET, _mapVersesToBoxDue(filteredState.filteredVerses, VerseOrder.ALPHABET));
    } else {
      return OrderInProgress();
    }
  }


  static List<Verse> _mapVersesToBoxDue(List<Verse> verses, VerseOrder order) {
    final result = verses.where((verse) {
      return verse.due;
    }).toList();
    result.sort(OrderedVersesBloc.compare(order));
    return result;
  }
}

