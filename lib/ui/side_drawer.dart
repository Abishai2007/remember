import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/bloc/bloc_provider.dart';
import 'package:remem_me/bloc/overview_bloc.dart';
import 'package:remem_me/bloc/preference_bloc.dart';
import 'package:remem_me/database/database.dart';
import 'package:remem_me/ui/deck_edit_page.dart';
import 'package:remem_me/ui/tag_page.dart';
import 'package:remem_me/util/theme.dart';
import 'package:tuple/tuple.dart';

import '../l10n.dart';
import 'login_dialog.dart';
import 'preference_page.dart';
import 'score_page.dart';

class SideDrawer extends StatefulWidget {
  @override
  State<StatefulWidget> createState() => _SideDrawerState();
}

class _SideDrawerState extends State<SideDrawer> {
  bool isDeckOpen = true;

  @override
  Widget build(BuildContext ctx) {
    final items = <Widget>[];
    items.add(_header(ctx));
    if (isDeckOpen) {
      items.add(_deckMenu(ctx));
    } else {
      items.add(_deckList(ctx));
      items.add(_btnAddDeck(ctx));
    }
    return Drawer(
      // Add a ListView to the drawer. This ensures the user can scroll
      // through the options in the drawer if there isn't enough vertical
      // space to fit everything.
      child: ListView(
        // Important: Remove any padding from the ListView.
        padding: EdgeInsets.zero,
        children: items,
      ),
    );
  }

  UserAccountsDrawerHeader _header(BuildContext ctx) {
    final bloc = BlocProvider.of<OverviewBloc>(ctx);
    return UserAccountsDrawerHeader(
      accountName: StreamBuilder(
          stream: bloc.currentDeck$,
          builder: (BuildContext context, AsyncSnapshot<Deck> snapshot) => Text(
                snapshot.hasData ? snapshot.data.title : '',
                style: Theme.of(context).textTheme.title,
              )),
      accountEmail: null,
      onDetailsPressed: () {
        setState(() => isDeckOpen = !isDeckOpen);
      },
      decoration: BoxDecoration(
        color: RememMeTheme.appColor,
      ),
    );
  }

  Widget _deckMenu(BuildContext ctx) {
    final bloc = BlocProvider.of<OverviewBloc>(ctx);
    return Column(children: [
      ListTile(
        leading: Icon(Icons.folder_open),
        title: Text(L10ns.of(ctx).translate('menu_deck')),
        onTap: () async {
          Navigator.pop(ctx);
          await Navigator.push(
            ctx,
            CupertinoPageRoute(
                builder: (ctx) => DeckEditPage(deck: bloc.currentDeck.createCompanion(false))),
          );
          bloc.fetchCurrentDeck();
        },
      ),
      ListTile(
        leading: Icon(Icons.label_outline),
        title: Text(L10ns.of(ctx).translate('menu_tags')),
        onTap: () async {
          Navigator.pop(ctx);
          await Navigator.push(
            ctx,
            CupertinoPageRoute(builder: (ctx) => TagPage()),
          );
          bloc.fetchTags();
        },
      ),
      ListTile(
        leading: Icon(Icons.trending_up),
        title: Text(L10ns.of(ctx).translate('menu_scores')),
        onTap: () async {
          Navigator.pop(ctx);
          Navigator.push(
            ctx,
            CupertinoPageRoute(builder: (ctx) => ScorePage()),
          );
        },
      ),
      ListTile(
        leading: Icon(Icons.settings),
        title: Text(L10ns.of(ctx).translate('menu_settings')),
        onTap: () {
          Navigator.pop(ctx);
          Navigator.push(
            ctx,
            CupertinoPageRoute(builder: (ctx) => PreferencePage()),
          );
        },
      ),
      ListTile(
        leading: Icon(Icons.cloud_download),
        title: Text(L10ns.of(ctx).translate('menu_legacy_import')),
        onTap: () async {
          await showDialog<int>(
          context: ctx,
          builder: (BuildContext context) =>
          LoginDialog());
          Navigator.pop(ctx);
        },
      ),
    ]);
  }

  Widget _deckList(BuildContext ctx) {
    final bloc = BlocProvider.of<OverviewBloc>(ctx);
    final prefs = BlocProvider.of<PreferenceBloc>(ctx);
    return StreamBuilder(
      stream: bloc.deckInfo$,
      builder: (BuildContext context,
          AsyncSnapshot<List<Tuple2<Deck, int>>> snapshot) {
        if (snapshot.hasData) {
          return Column(
              children: snapshot.data
                  .map((tuple) => ListTile(
                      leading: Icon(Icons.folder),
                      title: Text(tuple.item1.title),
                      trailing: Text(tuple.item2.toString()),
                      onTap: () async {
                        bloc.setCurrentDeck(tuple.item1);
                        bloc.fetchVerses();
                        prefs.getAndUpdate(
                            'prefCurrentDeck', tuple.item1.id.toString());
                        Navigator.pop(ctx);
                      }))
                  .toList());
        }
        return SizedBox.shrink();
      },
    );
  }

  Widget _btnAddDeck(BuildContext ctx) {
    final bloc = BlocProvider.of<OverviewBloc>(ctx);
    return ListTile(
      leading: Icon(Icons.add),
      title: Text(L10ns.of(ctx).translate('Deck_add')),
      onTap: () async {
        Navigator.pop(ctx);
        final id = await Navigator.push(
          ctx,
          CupertinoPageRoute(builder: (ctx) => DeckEditPage(deck: DecksCompanion())),
        );
        print('New deck: $id');
        bloc.fetchDecks();
      },
    );
  }
}
