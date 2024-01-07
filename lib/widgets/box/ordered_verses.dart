import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logging/logging.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/ordered_verses/ordered_verses.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/widgets/widgets.dart';

class OrderedVerses extends StatefulWidget {
  static final _log = Logger('OrderedVerses');

  const OrderedVerses({super.key});

  @override
  State<OrderedVerses> createState() => _OrderedVersesState();
}

class _OrderedVersesState extends State<OrderedVerses>
    with AutomaticKeepAliveClientMixin<OrderedVerses> {
  static final _scrollController = ScrollController();

  @override
  Widget build(BuildContext ctx) {
    OrderedVerses._log.fine('$runtimeType.build Builder');
    return BlocBuilder<OrderedVersesBloc, OrderedVersesState>(
        builder: (BuildContext ctx, OrderedVersesState orderedVersesState) {
      if (orderedVersesState is OrderInProgress) {
        return LoadingIndicator();
      } else if (orderedVersesState is OrderSuccess &&
          orderedVersesState.verses.length > 0) {
        OrderedVerses._log.fine(
            '$runtimeType.build VersesList from orderedVersesState $orderedVersesState');
        return Stack(children: [
          VersesList(
              scrollController: _scrollController,
              verses: orderedVersesState.verses,
              createTile: (verse) => SelectableVerseTile(verse)),
          if (orderedVersesState.isUpdating) LoadingIndicator(),
        ]);
      } else {
        IconData icon;
        switch (BlocProvider.of<OrderedVersesBloc>(ctx).box) {
          case VerseBox.NEW:
            icon = Icons.inbox_rounded;
            break;
          case VerseBox.DUE:
            icon = Icons.check_box_outline_blank_rounded;
            break;
          case VerseBox.KNOWN:
          default:
            icon = Icons.check_box_rounded;
            break;
        }
        return EmptyList(icon: icon);
      }
    });
  }

  @override
  bool get wantKeepAlive => true;
}
