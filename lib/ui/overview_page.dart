import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:remem_me/bloc/bloc_provider.dart';
import 'package:remem_me/bloc/inverse_bloc.dart';
import 'package:remem_me/bloc/overview_bloc.dart';
import 'package:remem_me/bloc/preference_bloc.dart';
import 'package:remem_me/model/verse.dart';
import 'package:remem_me/repository/verse_repository.dart';
import 'package:remem_me/ui/empty.dart';
import 'package:remem_me/ui/flashcard_page.dart';
import 'package:remem_me/ui/loading.dart';
import 'package:remem_me/ui/overview_tile.dart';
import 'package:remem_me/ui/preference_page.dart';
import 'package:remem_me/ui/verse_edit_page.dart';
import 'package:remem_me/util/remem_me_icons_icons.dart';

import '../l10n.dart';
import '../main.dart';
import 'scaled_text.dart';

class OverviewPage extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return BlocProvider(
        bloc: OverviewBloc(
            VerseRepository(), BlocProvider.of<PreferenceBloc>(ctx)),
        child: _OverviewScreen());
  }
}

class _OverviewScreen extends StatefulWidget {
  const _OverviewScreen({Key key}) : super(key: key);

  @override
  _OverviewState createState() => _OverviewState();
}

class _OverviewState extends State<_OverviewScreen>
    with TickerProviderStateMixin {
  final int _tabLength = 3;
  TabController _tabController;

  void _initTabController(BuildContext ctx) {
    final bloc = BlocProvider.of<OverviewBloc>(ctx);
    _tabController = TabController(vsync: this, length: _tabLength);
    _tabController
        .addListener(() => bloc.setTab(ListTab.values[_tabController.index]));
    bloc.tab$.take(1).listen((tab) => _tabController.index = tab.index);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext ctx) {
    if (_tabController == null) {
      _initTabController(ctx);
    }
    return Scaffold(
        resizeToAvoidBottomPadding: false,
        appBar: _appBar(ctx, _tabBar(ctx)),
        drawer: _drawer(ctx),
        body: TabBarView(controller: _tabController, children: [
          _overview(ctx, ListTab.NEW),
          _overview(ctx, ListTab.DUE),
          _overview(ctx, ListTab.KNOWN)
        ]),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: _floatingActionButton(ctx));
  }

  Widget _appBar(BuildContext ctx, PreferredSizeWidget tabBar) {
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

  Widget _tabBar(BuildContext ctx) {
    final bloc = BlocProvider.of<OverviewBloc>(ctx);
    return PreferredSize(
        preferredSize: const Size(double.infinity, kToolbarHeight),
        child: StreamBuilder(
            stream: bloc.count$,
            builder:
                (BuildContext ctx, AsyncSnapshot<Map<ListTab, int>> snapshot) {
              final count = snapshot.data ??
                  {
                    ListTab.NEW: 0,
                    ListTab.DUE: 0,
                    ListTab.KNOWN: 0,
                    ListTab.ALL: 0
                  };
              final listTabs = <Tab>[
                Tab(
                    text:
                        '${L10ns.of(ctx).translate('tabNew')} ${count[ListTab.NEW]}',
                    icon: Icon(Icons.inbox)),
                Tab(
                    text:
                        '${L10ns.of(ctx).translate('tabDue')} ${count[ListTab.DUE]}',
                    icon: Icon(Icons.check_box_outline_blank)),
                Tab(
                    text:
                        '${L10ns.of(ctx).translate('tabKnown')} ${count[ListTab.KNOWN]}',
                    icon: Icon(Icons.check_box))
              ];
              return TabBar(controller: _tabController, tabs: listTabs);
            }));
  }

  Widget _floatingActionButton(BuildContext ctx) {
    final bloc = BlocProvider.of<OverviewBloc>(ctx);
    return StreamBuilder(
        stream: bloc.tab$,
        builder: (BuildContext context, AsyncSnapshot<ListTab> snapshot) {
          if (snapshot.hasData) {
            switch (snapshot.data) {
              case ListTab.NEW:
                return _addButton(ctx);
              case ListTab.DUE:
                return _reviewButton(ctx);
              case ListTab.KNOWN:
                return _inverseButton(ctx);
              default:
                return _reviewButton(ctx);
            }
          } else {
            return _addButton(ctx);
          }
        });
  }

  Widget _addButton(BuildContext ctx) {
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
        backgroundColor: Theme.of(ctx).primaryColor,
        child: Icon(
          Icons.add,
          size: 32.0,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _reviewButton(BuildContext ctx) {
    final bloc = BlocProvider.of<OverviewBloc>(ctx);
    return Padding(
      padding: EdgeInsets.only(bottom: 24.0),
      child: FloatingActionButton(
        elevation: 5.0,
        onPressed: () {
          bloc.flashcardMode = FlashcardMode.FLIP;
          bloc.setPosition(0);
          Navigator.push(
            ctx,
            MaterialPageRoute(builder: (ctx) => FlashcardPage(bloc)),
          );
        },
        backgroundColor: Theme.of(ctx).primaryColor,
        child: Icon(
          RememMeIcons.cards_filled,
          size: 32.0,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _inverseButton(BuildContext ctx) {
    final bloc = BlocProvider.of<OverviewBloc>(ctx);
    final prefs = BlocProvider.of<PreferenceBloc>(ctx);
    return Padding(
      padding: EdgeInsets.only(bottom: 24.0),
      child: FloatingActionButton(
        elevation: 5.0,
        onPressed: () {
          Navigator.push(
            ctx,
            MaterialPageRoute(
                builder: (ctx) => BlocProvider<OverviewBloc>(
                    bloc: InverseBloc(bloc.currentList$, ListTab.KNOWN, prefs),
                    child: FlashcardPage())),
          );
        },
        backgroundColor: Theme.of(ctx).primaryColor,
        child: Icon(
          RememMeIcons.cards_outline,
          size: 32.0,
          color: Colors.white,
        ),
      ),
    );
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
