import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/widgets/widgets.dart';

import '../l10n.dart';

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return  DefaultTabController(
        length: 3,
        child: Scaffold(
          appBar: AppBar(
            title: Text(L10ns.of(ctx).t8('app_name')),
            actions: [
              SearchAction(),
              FilterButton(
                visible: true,
              ),
              ExtraActions(),
            ],
            bottom: BoxTabBar(),
          ),
          body: TabBarView(children: [
            BlocProvider<OrderedVersesBloc>.value(
              value: BlocProvider.of<OrderedVersesNewBloc>(ctx),
              child: FilteredVerses(),
            ),
            BlocProvider<OrderedVersesBloc>.value(
              value: BlocProvider.of<OrderedVersesDueBloc>(ctx),
              child: FilteredVerses(),
            ),
            BlocProvider<OrderedVersesBloc>.value(
              value: BlocProvider.of<OrderedVersesKnownBloc>(ctx),
              child: FilteredVerses(),
            ),
          ]),
          floatingActionButton: BoxFab(),
          drawer: NavigationDrawer(),
/*          bottomNavigationBar: TabSelector(
            activeTab: activeTab,
            onTabSelected: (tab) =>
                BlocProvider.of<TabBloc>(context).add(TabUpdated(tab)),
          ),*/
        ));
  }

}
