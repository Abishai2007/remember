import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/widgets/navigation_drawer.dart';
import 'package:remem_me/widgets/widgets.dart';
import 'package:verses_app_core/verses_app_core.dart';

import '../l10n.dart';

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return DefaultTabController(
        length: 3,
        child: Scaffold(
          appBar: AppBar(
            title: Text(L10ns.of(ctx).t8('app_name')),
            actions: [
              FilterButton(visible: true,),
              ExtraActions(),
            ],
            bottom: TabBar(  // todo: display "all" without tabs, from top actions
              tabs: [
                Tab(icon: Icon(Icons.inbox), text: L10ns.of(ctx).t8('new_verses'),),
                Tab(icon: Icon(Icons.check_box_outline_blank), text: L10ns.of(ctx).t8('due_verses'),),
                Tab(icon: Icon(Icons.check_box), text: L10ns.of(ctx).t8('reviewed_verses'),),
              ],
            ),
          ),
          body: TabBarView(
              children: [
                NewVerses(),
                DueVerses(),
                KnownVerses(),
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
        )
    );
  }
}
