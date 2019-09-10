import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:remem_me/bloc/bloc_provider.dart';
import 'package:remem_me/bloc/overview_bloc.dart';
import 'package:remem_me/model/verse.dart';
import 'package:remem_me/ui/empty.dart';
import 'package:remem_me/ui/loading.dart';
import 'package:remem_me/ui/overview_tile.dart';
import 'package:remem_me/ui/preference_page.dart';
import 'package:remem_me/ui/verse_edit_page.dart';
import 'package:tuple/tuple.dart';

import '../l10n.dart';
import '../main.dart';
import 'scaled_text.dart';

class OverviewPage extends StatefulWidget {
  const OverviewPage({Key key}) : super(key: key);

  @override
  _OverviewScreen createState() => _OverviewScreen();
}

class _OverviewScreen extends State<OverviewPage>
    with SingleTickerProviderStateMixin {
  List<Tab> _listTabs;
  TabController _tabController;

  void _initTabs(BuildContext ctx, Tuple4 tuple) async {
    final bloc = BlocProvider.of<OverviewBloc>(ctx);
    _listTabs = <Tab>[
      Tab(
          text: '${L10ns.of(ctx).translate('tabNew')} ${tuple.item1}',
          icon: Icon(Icons.inbox)),
      Tab(
          text: '${L10ns.of(ctx).translate('tabDue')} ${tuple.item2}',
          icon: Icon(Icons.check_box_outline_blank)),
      Tab(
          text: '${L10ns.of(ctx).translate('tabKnown')} ${tuple.item3}',
          icon: Icon(Icons.check_box))
    ];
    // todo: get _visibleTabs from OverviewBloc
    _tabController = TabController(vsync: this, length: _listTabs.length);
    _tabController
        .addListener(() => bloc.setTab(ListTab.values[_tabController.index]));
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext ctx) {
    return StreamBuilder(
        stream: BlocProvider.of<OverviewBloc>(ctx).count$,
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            _initTabs(ctx, snapshot.data);
          } else if (_tabController == null) {
            return Text('Loading');
          }
          return Scaffold(
              resizeToAvoidBottomPadding: false,
              appBar: _appBar(
                  ctx, TabBar(controller: _tabController, tabs: _listTabs)),
              drawer: _drawer(ctx),
              body: TabBarView(controller: _tabController, children: [
                _overview(ctx, ListTab.NEW),
                _overview(ctx, ListTab.DUE),
                _overview(ctx, ListTab.KNOWN)
              ]),
              floatingActionButtonLocation:
                  FloatingActionButtonLocation.centerDocked,
              floatingActionButton: _floatingButton(ctx));
        });
  }

  Widget _floatingButton(BuildContext ctx) {
    return Padding(
      padding: EdgeInsets.only(bottom: 24.0),
      child: FloatingActionButton(
        elevation: 5.0,
        onPressed: () async {
          final id = await Navigator.push(
            ctx,
            CupertinoPageRoute(builder: (ctx) => VerseEditPage()),
          );
          print('New verse: $id');
          BlocProvider.of<OverviewBloc>(ctx).fetchVerses();
        },
        backgroundColor: Colors.white,
        child: Icon(
          Icons.add,
          size: 32.0,
          color: Colors.indigoAccent,
        ),
      ),
    );
  }

  Widget _appBar(BuildContext ctx, TabBar tabBar) {
    return AppBar(
        title: Text("Collection Name"),
        actions: <Widget>[
          IconButton(
            icon: Icon(Icons.search),
            onPressed: () {
              _showVerseSearchSheet(ctx);
            },
          )
        ],
        bottom: tabBar);
  }

  Widget _overview(BuildContext ctx, ListTab tab) {
    final bloc = BlocProvider.of<OverviewBloc>(ctx);
    return StreamBuilder(
      stream: bloc.list$(tab),
      builder: (BuildContext ctx, AsyncSnapshot<List<Verse>> snapshot) {
        return snapshot.hasData
            ? snapshot.data.length > 0
                ? _listWidget(ctx, tab, snapshot)
                : Empty()
            : Loading();
      },
    );
  }

  Widget _listWidget(
      BuildContext ctx, ListTab tab, AsyncSnapshot<List<Verse>> snapshot) {
    return ListView.builder(
      itemCount: snapshot.data.length,
      itemBuilder: (ctx, itemPosition) {
        Verse verse = snapshot.data[itemPosition];
        return OverviewTile(
          verse: verse,
          position: itemPosition,
        );
      },
    );
  }

  Widget _drawer(BuildContext ctx) {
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
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

// todo: enter search term in app bar, keep query in bloc/state
  void _showVerseSearchSheet(BuildContext ctx) {
    final _verseSearchDescriptionFormController = TextEditingController();
    showModalBottomSheet(
        context: ctx,
        builder: (builder) {
          return new Padding(
            padding:
                EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
            child: new Container(
              color: Colors.transparent,
              child: new Container(
                height: 230,
                decoration: new BoxDecoration(
                    color: Colors.white,
                    borderRadius: new BorderRadius.only(
                        topLeft: const Radius.circular(10.0),
                        topRight: const Radius.circular(10.0))),
                child: Padding(
                  padding: EdgeInsets.only(
                      left: 15, top: 25.0, right: 15, bottom: 30),
                  child: ListView(
                    children: <Widget>[
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: <Widget>[
                          Expanded(
                            child: TextFormField(
                              controller: _verseSearchDescriptionFormController,
                              textInputAction: TextInputAction.newline,
                              maxLines: 4,
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.w400),
                              autofocus: true,
                              decoration: const InputDecoration(
                                hintText: 'Search for verse...',
                                labelText: 'Search *',
                                labelStyle: TextStyle(
                                    color: Colors.indigoAccent,
                                    fontWeight: FontWeight.w500),
                              ),
                              validator: (String value) {
                                return value.contains('@')
                                    ? 'Do not use the @ char.'
                                    : null;
                              },
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.only(left: 5, top: 15),
                            child: CircleAvatar(
                              backgroundColor: Colors.indigoAccent,
                              radius: 18,
                              child: IconButton(
                                icon: Icon(
                                  Icons.search,
                                  size: 22,
                                  color: Colors.white,
                                ),
                                onPressed: () {
                                  /*This will get all todos
                                  that contains similar string
                                  in the textform
                                  */
                                  BlocProvider.of<OverviewBloc>(ctx).fetchVerses(
                                      query:
                                          _verseSearchDescriptionFormController
                                              .value.text);
                                  //dismisses the bottomsheet
                                  Navigator.pop(ctx);
                                },
                              ),
                            ),
                          )
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        });
  }
}
