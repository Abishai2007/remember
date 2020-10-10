import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/ordered_verses/ordered_verses.dart';
import 'package:remem_me/models/models.dart';

import '../l10n.dart';
import 'svg.dart';
import 'widgets.dart';

class BoxTabBar extends StatelessWidget implements PreferredSizeWidget {
  @override
  Widget build(BuildContext ctx) {
    final controller = DefaultTabController.of(ctx);
    controller.addListener(() {
      if (!controller.indexIsChanging) {
        BlocProvider.of<TabBloc>(ctx)
            .add(TabUpdated(BoxTab.values[controller.index]));
      }
    });
    return TabBar(
      // todo: display "all" without tabs, from top actions
      tabs: [
        _BoxTab(iconData: Icons.inbox, l10nKey: 'new_verses', tab: BoxTab.NEW),
        _BoxTab(
            iconData: Icons.check_box_outline_blank,
            l10nKey: 'due_verses',
            tab: BoxTab.DUE),
        _BoxTab(
            iconData: Icons.check_box,
            l10nKey: 'reviewed_verses',
            tab: BoxTab.KNOWN),
      ],
      onTap: (i) async {
        if (!controller.indexIsChanging) {
          print('*********** Show Dialog for ${BoxTab.values[i]} ***********');
          switch (await showDialog<VerseOrder>(
              context: ctx,
              builder: (BuildContext context) {
                return SimpleDialog(
                  title: Text('Order ${BoxTab.values[i]} by'),
                  children: <Widget>[
                    SimpleDialogOption(
                      onPressed: () {
                        Navigator.pop(context, VerseOrder.ALPHABET);
                      },
                      child: const Text('Alphabet'),
                    ),
                    SimpleDialogOption(
                      onPressed: () {
                        Navigator.pop(context, VerseOrder.BIBLE);
                      },
                      child: const Text('Bible'),
                    ),
                  ],
                );
              })) {
            case VerseOrder.ALPHABET:
              // Let's go.
              // ...
              break;
            case VerseOrder.BIBLE:
              // ...
              break;
            case VerseOrder.TOPIC:
              // TODO: Handle this case.
              break;
            case VerseOrder.DATE:
              // TODO: Handle this case.
              break;
            case VerseOrder.PROGRESS:
              // TODO: Handle this case.
              break;
            case VerseOrder.RANDOM:
              // TODO: Handle this case.
              break;
          }
        }
      },
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(72.0);
}

class _BoxTab extends StatelessWidget {
  final BoxTab tab;
  final String l10nKey;
  final IconData iconData;

  const _BoxTab({Key key, this.tab, this.l10nKey, this.iconData})
      : super(key: key);

  @override
  Widget build(BuildContext ctx) {
    return BlocBuilder<TabBloc, BoxTab>(builder: (context, state) {
      final List<Widget> stackItems = [
        SizedBox(
            width: double.infinity,
            child: Tab(
              icon: Icon(iconData),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(L10ns.of(ctx).t8(l10nKey) + ' '),
                  _boxCount(tab),
                ],
              ),
            )),
      ];
      if (state == tab) {
        stackItems.add(Positioned(
          bottom: 2,
          right: 0,
          child: SvgAsset(
            'triangle',
            height: 10,
          ),
        ));
      }

      return Stack(children: stackItems);
    });
  }

  Widget _boxCount(BoxTab tab) {
    switch (tab) {
      case BoxTab.NEW:
        return BoxCount<OrderedVersesNewBloc>();
      case BoxTab.DUE:
        return BoxCount<OrderedVersesDueBloc>();
      case BoxTab.KNOWN:
        return BoxCount<OrderedVersesKnownBloc>();
      case BoxTab.ALL:
        return BoxCount<OrderedVersesBloc>();
    }
  }
}
