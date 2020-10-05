import 'package:flutter/material.dart';
import 'package:verses_app_core/verses_app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_verses/blocs/blocs.dart';
import 'package:flutter_verses/widgets/widgets.dart';
import 'package:flutter_verses/localization.dart';
import 'package:flutter_verses/models/models.dart';

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TabBloc, AppTab>(
      builder: (context, activeTab) {
        return Scaffold(
          appBar: AppBar(
            title: Text(FlutterBlocLocalizations.of(context).appTitle),
            actions: [
              FilterButton(visible: activeTab == AppTab.verses),
              ExtraActions(),
            ],
          ),
          body: activeTab == AppTab.verses ? FilteredVerses() : Stats(),
          floatingActionButton: FloatingActionButton(
            key: ArchSampleKeys.addVerseFab,
            onPressed: () {
              Navigator.pushNamed(context, ArchSampleRoutes.addVerse);
            },
            child: Icon(Icons.add),
            tooltip: ArchSampleLocalizations.of(context).addVerse,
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
