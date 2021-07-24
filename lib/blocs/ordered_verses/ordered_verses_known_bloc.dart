import 'package:meta/meta.dart';
import 'package:remem_me/blocs/ordered_verses/ordered_verses.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/verse_service.dart';

import '../blocs.dart';

class OrderedVersesKnownBloc extends OrderedVersesBloc {

  OrderedVersesKnownBloc({@required filteredBloc})
      : super(box: Box.KNOWN, filteredBloc: filteredBloc);


  @override
  mapVersesToBox(List<Verse> verses, VerseOrder order) {
    return VerseService().mapVersesToBoxKnown(verses, order);
  }

}
