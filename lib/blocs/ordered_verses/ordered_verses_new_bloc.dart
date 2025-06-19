import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:remem_me/models/models.dart';
import 'package:repository/repository.dart';

import '../../util/util.dart';
import '../blocs.dart';

class OrderedVersesNewBloc extends OrderedVersesBloc {

  OrderedVersesNewBloc()
      : super(box: VerseBox.NEW);


  @override
  Future<List<Verse>> mapVersesToBox(List<Verse>? verses, VerseOrder order) {
    return compute(VerseUtil.mapVersesToBoxNew, (verses: verses!, order: order));
  }

  @override
  VerseOrder get currentOrder {
    final account = I<CurrentAccount>().state;
    return account?.orderNew ?? VerseOrder.CANON; // Default to CANON if account is null
  }

  @override
  Account currentAccountWithOrder(VerseOrder order) {
    final account = I<CurrentAccount>().state;
    if (account == null) {
      throw StateError('Cannot update order: no current account');
    }
    return account.copyWith(orderNew: order);
  }

}
