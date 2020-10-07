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
  Widget build(BuildContext context) {
    return BlocBuilder<TabBloc, AppTab>(
      builder: (context, activeTab) {
        return Scaffold(
          appBar: AppBar(
            title: Text(L10ns.of(context).t8('app_name')),
            actions: [
              FilterButton(visible: activeTab == AppTab.verses),
              ExtraActions(),
            ],
          ),
          body: activeTab == AppTab.verses ? FilteredVerses() : Scores(),
          floatingActionButton: FloatingActionButton(
            key: ArchSampleKeys.addVerseFab,
            onPressed: () {
              Navigator.pushNamed(context, ArchSampleRoutes.addVerse);
            },
            child: Icon(Icons.add),
            tooltip: L10ns.of(context).t8('menu_add'),
          ),
          drawer: NavigationDrawer(),
          bottomNavigationBar: TabSelector(
            activeTab: activeTab,
            onTabSelected: (tab) =>
                BlocProvider.of<TabBloc>(context).add(TabUpdated(tab)),
          ),
        );
      },
    );
  }
}
