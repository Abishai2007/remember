import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/text_to_speech/tts.dart';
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
          floatingActionButton: _fabRow(ctx),
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerFloat,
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
          flexibleSpace: Container(
            decoration: new BoxDecoration(
              gradient: new LinearGradient(
                  colors: [
                    Color(0xFFdd1133),
                    Color(0xFFb31133),
                  ],
                  begin: const FractionalOffset(0.0, 0.0),
                  end: const FractionalOffset(0.0, 1.0),
                  tileMode: TileMode.clamp),
            ),
          ),
          title: BlocBuilder<AccountsBloc, EntitiesState<AccountEntity>>(
              builder: (context, state) => Text(_title(state, ctx))),
          actions: [
            SearchAction(),
 //           FilterButton(
 //             visible: true,
 //           ),
 //           ExtraActions(),
          ],
          bottom: BoxTabBar(),
        ),
        overlay: SelectionBar());
  }

  String _title(EntitiesState<AccountEntity> state, BuildContext ctx) {
    if(state is AccountsLoadSuccess && state.currentAccount != null) {
      return state.currentAccount.name;
    } else {
      return L10ns.of(ctx).t8('app_name');
    }
  }

  
  Widget _fabRow(BuildContext ctx) {
    return BlocBuilder<TtsBloc, TtsState>(
        builder: (BuildContext ctx, TtsState state) {
          return state is TtsOn ? TtsFabRow() : BoxFabRow();
    });
  }
}
