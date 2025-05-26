import 'package:app_core/app_core.dart';
import 'package:remem_me/models/models.dart';
import 'package:repository/repository.dart';

import '../../util/util.dart';
import '../blocs.dart';

class OrderedVersesKnownBloc extends OrderedVersesBloc {

  OrderedVersesKnownBloc()
      : super(box: VerseBox.KNOWN);


  @override
  mapVersesToBox(List<Verse>? verses, VerseOrder order) {
    return VerseUtil.mapVersesToBoxKnown(verses!, order);
  }

  @override
  VerseOrder get currentOrder {
    final account = I<CurrentAccount>().state;
    return account?.orderKnown ?? VerseOrder.DATE; // Default to DATE if account is null
  }

  @override
  Account currentAccountWithOrder(VerseOrder order) {
    final account = I<CurrentAccount>().state;
    if (account == null) {
      throw StateError('Cannot update order: no current account');
    }
    return account.copyWith(orderKnown: order);
  }

}
