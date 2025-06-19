import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:remem_me/models/models.dart';
import 'package:repository/repository.dart';

import '../../util/verse_util.dart';
import '../blocs.dart';

class OrderedVersesDueBloc extends OrderedVersesBloc {
  OrderedVersesDueBloc() : super(box: VerseBox.DUE);

  @override
  Future<List<Verse>> mapVersesToBox(List<Verse>? verses, VerseOrder order) {
    final today = I<DateService>().today;
    return compute(VerseUtil.mapVersesToBoxDue, (verses: verses!, order: order, today: today));
  }

  @override
  VerseOrder get currentOrder {
    final account = I<CurrentAccount>().state;
    return account?.orderDue ?? VerseOrder.LEVEL; // Default to LEVEL if account is null
  }

  @override
  Account currentAccountWithOrder(VerseOrder order) {
    final account = I<CurrentAccount>().state;
    if (account == null) {
      throw StateError('Cannot update order: no current account');
    }
    return account.copyWith(orderDue: order);
  }
}
