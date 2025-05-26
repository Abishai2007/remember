import 'package:app_core/app_core.dart';
import 'package:remem_me/models/models.dart';
import 'package:repository/repository.dart';

import '../../util/verse_util.dart';
import '../blocs.dart';

class OrderedVersesAllBloc extends OrderedVersesBloc {
  OrderedVersesAllBloc()
      : super(box: VerseBox.ALL);

  @override
  mapVersesToBox(List<Verse>? verses, VerseOrder order) {
    return VerseUtil.mapVersesToBoxAll(verses!, order);
  }

  @override
  VerseOrder get currentOrder {
    final account = I<CurrentAccount>().state;
    return account?.orderAll ?? VerseOrder.CANON; // Default to CANON if account is null
  }

  @override
  Account currentAccountWithOrder(VerseOrder order) {
    final account = I<CurrentAccount>().state;
    if (account == null) {
      throw StateError('Cannot update order: no current account');
    }
    return account.copyWith(orderAll: order);
  }
}
