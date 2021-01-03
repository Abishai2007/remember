import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/l10n.dart';
import 'package:remem_me/widgets/widgets.dart';
import 'package:repository_core/repository_core.dart';

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return DefaultTabController(
        length: 3,
        child: Scaffold(
          appBar: _appBar(ctx),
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

  PreferredSizeWidget _appBar(BuildContext ctx) {
    return StackedBar(
        base: AppBar(
          title: BlocBuilder<AccountsBloc, EntitiesState<AccountEntity>>(
              builder: (context, state) => Text(state is AccountsLoadSuccess
                  ? state.currentAccount.name
                  : L10ns.of(ctx).t8('app_name'))),
          actions: [
            SearchAction(),
            FilterButton(
              visible: true,
            ),
            ExtraActions(),
          ],
          bottom: BoxTabBar(),
        ),
        overlay: SelectionBar());
  }
}
