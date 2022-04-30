import 'package:app_core/app_core.dart';
import 'package:remem_me/blocs/ordered_verses/ordered_verses.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/verse_service.dart';
import 'package:repository/repository.dart';

import '../current_account/current_account.dart';
import '../blocs.dart';

class OrderedVersesDueBloc extends OrderedVersesBloc {

  OrderedVersesDueBloc({required FilteredVersesBloc filteredBloc})
      : super(box: Box.DUE, filteredBloc: filteredBloc);


  @override
  mapVersesToBox(List<Verse>? verses, VerseOrder order) {
    return VerseService().mapVersesToBoxDue(verses!, order);
  }

  @override
  VerseOrder get currentOrder {
    return inject.get<CurrentAccount>().state!.orderDue;
  }

  @override
  Account currentAccountWithOrder(VerseOrder order) {
    return inject.get<CurrentAccount>().state!.copyWith(orderDue: order);
  }
}
