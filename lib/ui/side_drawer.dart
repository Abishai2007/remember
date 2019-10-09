import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/bloc/bloc_provider.dart';
import 'package:remem_me/bloc/overview_bloc.dart';
import 'package:remem_me/bloc/preference_bloc.dart';
import 'package:remem_me/model/collection.dart';
import 'package:tuple/tuple.dart';

import '../main.dart';
import 'preference_page.dart';
import 'scaled_text.dart';

class SideDrawer extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    final bloc = BlocProvider.of<OverviewBloc>(ctx);
    return Drawer(
      // Add a ListView to the drawer. This ensures the user can scroll
      // through the options in the drawer if there isn't enough vertical
      // space to fit everything.
      child: ListView(
        // Important: Remove any padding from the ListView.
        padding: EdgeInsets.zero,
        children: <Widget>[
          UserAccountsDrawerHeader(
            accountName: StreamBuilder(stream: bloc.currentCollection$,
      builder: (BuildContext context, AsyncSnapshot<Collection> snapshot) =>
          ScaledText(snapshot.hasData ? snapshot.data.title : '')),
            onDetailsPressed: () {
              bloc.toggleCollectionOpen();
            },
            decoration: BoxDecoration(
              color: RememMeApp.appColor,
            ),
          ),
          StreamBuilder(stream: bloc.isCollectionOpen$,
              builder: (BuildContext context, AsyncSnapshot<bool> snapshot) {
                if (snapshot.hasData && snapshot.data) {
                  return Column(children:
                  [ListTile(
                    title: ScaledText('Settings'),
                    onTap: () {
                      Navigator.pop(ctx);
                      Navigator.push(
                        ctx,
                        CupertinoPageRoute(builder: (ctx) => PreferencePage()),
                      );
                    },
                  ),
                    ListTile(
                      title: ScaledText('Item 2'),
                      onTap: () {
                        // Update the state of the app
                        // ...
                        // Then close the drawer
                        Navigator.pop(ctx);
                      },
                    ),
                  ]
                  );
                } else {
                  return _collectionList(ctx);
                }
              }
          ),

        ],
      ),
    );
  }

  _collectionList(BuildContext ctx) {
    final bloc = BlocProvider.of<OverviewBloc>(ctx);
    final prefs = BlocProvider.of<PreferenceBloc>(ctx);
    return StreamBuilder(
      stream: bloc.collectionInfo$,
      builder: (BuildContext context,
          AsyncSnapshot<List<Tuple3<Collection, int, bool>>> snapshot) {
        if (snapshot.hasData) {
          return Column(children: snapshot.data.map((tuple) =>
              ListTile(
                  leading: Icon(tuple.item3 ? Icons.folder_open : Icons.folder),
                  title: ScaledText(tuple.item1.title),
                  trailing: ScaledText(tuple.item2.toString()),
                  onTap: () async {
                    bloc.setCurrentCollection(tuple.item1);
                    bloc.fetchVerses();
                    prefs.getAndUpdate(
                        'prefCurrentCollection', tuple.item1.id.toString());
                    Navigator.pop(ctx);
                  }
              )).toList());
        }
        return SizedBox.shrink();
      },
    );
  }
}
