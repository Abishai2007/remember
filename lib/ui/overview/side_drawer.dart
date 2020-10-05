import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:remem_me/bloc/overview_bloc.dart';
import 'package:remem_me/bloc/preference_bloc.dart';
import 'package:remem_me/bloc/account_bloc.dart';
import 'package:remem_me/database/database.dart';
import 'package:remem_me/l10n.dart';
import 'package:remem_me/ui/account/account_page.dart';
import 'package:remem_me/ui/deck_edit_page.dart';
import 'package:remem_me/ui/tag_page.dart';
import 'package:tuple/tuple.dart';

import '../account/login_dialog.dart';
import '../preference_page.dart';
import '../score_page.dart';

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
    final bloc = Provider.of<OverviewBloc>(ctx);
    return UserAccountsDrawerHeader(
      accountName: StreamBuilder(
          stream: bloc.currentDeck$,
          builder: (BuildContext context, AsyncSnapshot<Deck> snapshot) => Text(
                snapshot.hasData ? snapshot.data.title : '',
                style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.w300),
              )),
      accountEmail: null,
      onDetailsPressed: () {
        setState(() => isDeckOpen = !isDeckOpen);
      },
      decoration: new BoxDecoration(
        gradient: new LinearGradient(
            colors: [Color(0xFFB30000), Color(0xFFDD1133), Color(0xFF880033)],
            begin: const FractionalOffset(0.0, 0.0),
            end: const FractionalOffset(1.0, 1.0),
            stops: [0.0, 0.5, 1.0],
            tileMode: TileMode.clamp),
      ),
    );
  }

  Widget _deckMenu(BuildContext ctx) {
    final bloc = Provider.of<OverviewBloc>(ctx);
    final account = Provider.of<AccountBloc>(ctx);
    return Column(children: [
      StreamBuilder(
        stream: account.replicationState$,
        builder: (BuildContext context,
                AsyncSnapshot<ReplicationState> snapshot) =>
            ListTile(
                leading: Icon(!snapshot.hasData ||
                        snapshot.data == ReplicationState.LOGGED_OUT
                    ? Icons.sync_disabled
                    : Icons.sync),
                title: Text(L10ns.of(ctx).translate('menu.account')),
                onTap: () async {
                  if (snapshot.data == ReplicationState.LOGGED_OUT) {
                    await showDialog<int>(
                        context: ctx, builder: (_) => LoginDialog(account));
                  }
                  Navigator.pop(ctx);
                  await Navigator.push(
                      ctx, CupertinoPageRoute(builder: (ctx) => AccountPage()));
                }),
      ),
      ListTile(
        leading: Icon(Icons.folder_open),
        title: Text(L10ns.of(ctx).translate('menu.deck')),
        onTap: () async {
          Navigator.pop(ctx);
          await Navigator.push(
            ctx,
            CupertinoPageRoute(
                builder: (ctx) => DeckEditPage(
                    deck: bloc.currentDeck.createCompanion(false))),
          );
          bloc.loadCurrentDeck();
        },
      ),
      ListTile(
        leading: Icon(Icons.label_outline),
        title: Text(L10ns.of(ctx).translate('menu.tags')),
        onTap: () async {
          Navigator.pop(ctx);
          await Navigator.push(
            ctx,
            CupertinoPageRoute(builder: (ctx) => TagPage()),
          );
          bloc.loadTags();
        },
      ),
      ListTile(
        leading: Icon(Icons.trending_up),
        title: Text(L10ns.of(ctx).translate('menu.scores')),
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
        title: Text(L10ns.of(ctx).translate('menu.settings')),
        onTap: () {
          Navigator.pop(ctx);
          Navigator.push(
            ctx,
            CupertinoPageRoute(builder: (ctx) => PreferencePage()),
          );
        },
      ),
    ]);
  }

  Widget _deckList(BuildContext ctx) {
    final bloc = Provider.of<OverviewBloc>(ctx);
    final prefs = Provider.of<PreferenceBloc>(ctx);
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
                        bloc.loadVerses();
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
    final bloc = Provider.of<OverviewBloc>(ctx);
    return ListTile(
      leading: Icon(Icons.add),
      title: Text(L10ns.of(ctx).translate('Deck_add')),
      onTap: () async {
        Navigator.pop(ctx);
        final id = await Navigator.push(
          ctx,
          CupertinoPageRoute(
              builder: (ctx) => DeckEditPage(deck: DecksCompanion())),
        );
        print('New deck: $id');
        bloc.loadDecks();
      },
    );
  }
}
