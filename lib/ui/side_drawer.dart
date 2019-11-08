import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/bloc/bloc_provider.dart';
import 'package:remem_me/bloc/overview_bloc.dart';
import 'package:remem_me/bloc/preference_bloc.dart';
import 'package:remem_me/model/collection.dart';
import 'package:remem_me/ui/collection_edit_page.dart';
import 'package:remem_me/ui/label_page.dart';
import 'package:remem_me/util/theme.dart';
import 'package:tuple/tuple.dart';

import '../l10n.dart';
import 'preference_page.dart';
import 'score_page.dart';

class SideDrawer extends StatefulWidget {
  @override
  State<StatefulWidget> createState() => _SideDrawerState();
}

class _SideDrawerState extends State<SideDrawer> {
  bool isCollectionOpen = true;

  @override
  Widget build(BuildContext ctx) {
    final items = <Widget>[];
    items.add(_header(ctx));
    if (isCollectionOpen) {
      items.add(_collectionMenu(ctx));
    } else {
      items.add(_collectionList(ctx));
      items.add(_btnAddCollection(ctx));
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
          stream: bloc.currentCollection$,
          builder: (BuildContext context, AsyncSnapshot<Collection> snapshot) =>
              Text(
                snapshot.hasData ? snapshot.data.title : '',
                style: Theme.of(context).textTheme.title,
              )),
      accountEmail: null,
      onDetailsPressed: () {
        setState(() => isCollectionOpen = !isCollectionOpen);
      },
      decoration: BoxDecoration(
        color: RememMeTheme.appColor,
      ),
    );
  }

  Widget _collectionMenu(BuildContext ctx) {
    final bloc = BlocProvider.of<OverviewBloc>(ctx);
    return Column(children: [
      ListTile(
        leading: Icon(Icons.folder_open),
        title: Text(L10ns.of(ctx).translate('menu_collection')),
        onTap: () {
          Navigator.pop(ctx);
          Navigator.push(
            ctx,
            CupertinoPageRoute(builder: (ctx) => CollectionEditPage(collection: bloc.currentCollection)),
          );
        },
      ),
      ListTile(
        leading: Icon(Icons.label_outline),
        title: Text(L10ns.of(ctx).translate('menu_labels')),
        onTap: () async {
          Navigator.pop(ctx);
          await Navigator.push(
            ctx,
            CupertinoPageRoute(builder: (ctx) => LabelPage()),
          );
          bloc.fetchLabels();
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
        title: Text('Item 2'),
        onTap: () {
          // Update the state of the app
          // ...
          // Then close the drawer
          Navigator.pop(ctx);
        },
      ),
    ]);
  }

  Widget _collectionList(BuildContext ctx) {
    final bloc = BlocProvider.of<OverviewBloc>(ctx);
    final prefs = BlocProvider.of<PreferenceBloc>(ctx);
    return StreamBuilder(
      stream: bloc.collectionInfo$,
      builder: (BuildContext context,
          AsyncSnapshot<List<Tuple2<Collection, int>>> snapshot) {
        if (snapshot.hasData) {
          return Column(
              children: snapshot.data
                  .map((tuple) => ListTile(
                      leading: Icon(Icons.folder),
                      title: Text(tuple.item1.title),
                      trailing: Text(tuple.item2.toString()),
                      onTap: () async {
                        bloc.setCurrentCollection(tuple.item1);
                        bloc.fetchVerses();
                        prefs.getAndUpdate(
                            'prefCurrentCollection', tuple.item1.id.toString());
                        Navigator.pop(ctx);
                      }))
                  .toList());
        }
        return SizedBox.shrink();
      },
    );
  }

  Widget _btnAddCollection(BuildContext ctx) {
    final bloc = BlocProvider.of<OverviewBloc>(ctx);
    return ListTile(
      leading: Icon(Icons.add),
      title: Text(L10ns.of(ctx).translate('Collection_add')),
      onTap: () async {
        Navigator.pop(ctx);
        final id = await Navigator.push(
          ctx,
          CupertinoPageRoute(builder: (ctx) => CollectionEditPage()),
        );
        print('New collection: $id');
        bloc.fetchCollections();
      },
    );
  }
}
