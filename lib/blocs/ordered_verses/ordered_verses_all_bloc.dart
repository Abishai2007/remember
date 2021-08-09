import 'package:meta/meta.dart';
import 'package:remem_me/blocs/ordered_verses/ordered_verses.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/verse_service.dart';
import 'package:repository_core/repository_core.dart';

import '../blocs.dart';

class OrderedVersesAllBloc extends OrderedVersesBloc {
  OrderedVersesAllBloc({required filteredBloc})
      : super(box: Box.ALL, filteredBloc: filteredBloc);

  @override
  mapVersesToBox(List<Verse>? verses, VerseOrder order) {
    return VerseService().mapVersesToBoxAll(verses!, order);
  }

  @override
  VerseOrder get currentOrder {
    return currentAccount!.orderAll;
  }

  @override
  Account currentAccountWithOrder(VerseOrder order) {
    return currentAccount!.copyWith(orderAll: order);
  }
}
