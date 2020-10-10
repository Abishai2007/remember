import 'package:flutter/material.dart';
import 'package:remem_me/blocs/ordered_verses/ordered_verses.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/widgets/widgets.dart';
import 'package:verses_app_core/verses_app_core.dart';

import '../l10n.dart';

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return  DefaultTabController(
        length: 3,
        child: Scaffold(
          appBar: buildAppBar(ctx),
          body: TabBarView(children: [
            FilteredVerses<OrderedVersesNewBloc>(tab: BoxTab.NEW),
            FilteredVerses<OrderedVersesDueBloc>(tab: BoxTab.DUE),
            FilteredVerses<OrderedVersesKnownBloc>(tab: BoxTab.KNOWN),
          ]),
          floatingActionButton: FloatingActionButton(
            key: ArchSampleKeys.addVerseFab,
            onPressed: () {
              Navigator.pushNamed(ctx, ArchSampleRoutes.addVerse);
            },
            child: Icon(Icons.add),
            tooltip: L10ns.of(ctx).t8('menu_add'),
          ),
          drawer: NavigationDrawer(),
/*          bottomNavigationBar: TabSelector(
            activeTab: activeTab,
            onTabSelected: (tab) =>
                BlocProvider.of<TabBloc>(context).add(TabUpdated(tab)),
          ),*/
        ));
  }

  AppBar buildAppBar(BuildContext ctx) {
    return AppBar(
          title: Text(L10ns.of(ctx).t8('app_name')),
          actions: [
            SearchAction(),
            FilterButton(
              visible: true,
            ),
            ExtraActions(),
          ],
          bottom: BoxTabBar(),
        );
  }
}
