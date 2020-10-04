import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/tab/tab.dart';
import 'package:remem_me/routes.dart';
import 'package:remem_me/widgets/remem_me_keys.dart';
import 'package:remem_me/widgets/widgets.dart';

import '../localization.dart';
import 'screens.dart';

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TabBloc, TabState>(
      builder: (context, activeTab) {
        return Scaffold(
          appBar: AppBar(
            title: Text(RememMeLocalizations.of(context).appTitle),
            actions: [
              FilterButton(visible: activeTab == TabState.NEW),
              ExtraActions(),
            ],
          ),
          body: activeTab == TabState.NEW ? FilteredVerses() : Stats(),
          floatingActionButton: FloatingActionButton(
            key: RememMeKeys.addVerseFab,
            onPressed: () {
              Navigator.pushNamed(context, RememMeRoutes.addVerse);
            },
            child: Icon(Icons.add),
            tooltip: RememMeLocalizations.of(context).addVerse,
          ),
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