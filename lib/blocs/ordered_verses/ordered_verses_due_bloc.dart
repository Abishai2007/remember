import 'package:meta/meta.dart';
import 'package:remem_me/blocs/ordered_verses/ordered_verses.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/verse_service.dart';

import '../blocs.dart';

class OrderedVersesDueBloc extends OrderedVersesBloc {

  OrderedVersesDueBloc({@required FilteredVersesBloc filteredBloc})
      : super(box: Box.DUE, filteredBloc: filteredBloc);


  @override
  mapVersesToBox(List<Verse> verses, VerseOrder order) {
    return VerseService().mapVersesToBoxDue(verses, order);
  }
}
