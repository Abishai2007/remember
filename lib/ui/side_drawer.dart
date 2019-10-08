import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/bloc/bloc_provider.dart';
import 'package:remem_me/bloc/overview_bloc.dart';
import 'package:remem_me/bloc/preference_bloc.dart';
import 'package:remem_me/model/collection.dart';

import '../main.dart';
import 'preference_page.dart';
import 'scaled_text.dart';

class SideDrawer extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return Drawer(
      // Add a ListView to the drawer. This ensures the user can scroll
      // through the options in the drawer if there isn't enough vertical
      // space to fit everything.
      child: ListView(
        // Important: Remove any padding from the ListView.
        padding: EdgeInsets.zero,
        children: <Widget>[
          DrawerHeader(
            child: ScaledText('Drawer Header'),
            decoration: BoxDecoration(
              color: RememMeApp.appColor,
            ),
          ),
          ListTile(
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
          _collectionList(ctx),
        ],
      ),
    );
  }

  _collectionList(BuildContext ctx) {
    final bloc = BlocProvider.of<OverviewBloc>(ctx);
    final prefs = BlocProvider.of<PreferenceBloc>(ctx);
    return StreamBuilder(
      stream: bloc.collections$,
      builder: (BuildContext context,
          AsyncSnapshot<List<Collection>> snapshot) {
        if (snapshot.hasData) {
          return Column(children: snapshot.data.map((collection) =>
              ListTile(
                  title: ScaledText(collection.title),
                  onTap: () async {
                    await prefs.getAndUpdate(
                        'prefCurrentCollection', collection.id.toString());
                    bloc.fetchVerses();
                    Navigator.pop(ctx);
                  }
              )).toList());
        }
        return Text('Not data');
      },
    );
  }
}
