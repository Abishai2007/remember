import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:moor/moor.dart' as moor;
import 'package:provider/provider.dart';
import 'package:remem_me/bloc/inverse_bloc.dart';
import 'package:remem_me/bloc/overview_bloc.dart';
import 'package:remem_me/bloc/preference_bloc.dart';
import 'package:remem_me/bloc/verse_list_bloc.dart';
import 'package:remem_me/database/database.dart';
import 'package:remem_me/ui/empty.dart';
import 'package:remem_me/ui/flashcard_page.dart';
import 'package:remem_me/ui/loading.dart';
import 'package:remem_me/ui/overview_tile.dart';
import 'package:remem_me/ui/side_drawer.dart';
import 'package:remem_me/ui/verse_edit_page.dart';
import 'package:remem_me/util/remem_me_icons_icons.dart';
import 'package:rxdart/rxdart.dart';
import 'package:tuple/tuple.dart';

import '../l10n.dart';
import 'order_select_dialog.dart';
import 'tag_select_dialog.dart';

/// Navigation endpoint for the main view
/// Creates and keeps a layout state needed for controlling the list tabs
class OverviewPage extends StatefulWidget {
  const OverviewPage({Key key}) : super(key: key);

  @override
  _OverviewState createState() => _OverviewState();
}

/// State keeping track of list tabs and their views
class _OverviewState extends State<OverviewPage> with TickerProviderStateMixin {
  final int _tabLength = 3;
  TabController _tabController;

  void _initTabController(BuildContext ctx) {
    final bloc = Provider.of<OverviewBloc>(ctx);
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
    final bloc = Provider.of<OverviewBloc>(ctx);
    final prefs = Provider.of<PreferenceBloc>(ctx);
    if (_tabController == null) {
      _initTabController(ctx);
    }
    final combined$ = ReplayConnectableStream(Rx.combineLatest3(
        bloc.currentDeck$,
        bloc.selection$,
        bloc.count$,
        (Deck deck, List<String> selection, Map<ListTab, int> count) =>
            Tuple3(deck, selection, count)));
    combined$.connect();
    return StreamBuilder<Tuple3<Deck, List<String>, Map<ListTab, int>>>(
        stream: combined$,
        builder: (context, snapshot) {
          String title;
          List<String> selection;
          Map<ListTab, int> count;
          if (snapshot.hasData) {
            title = snapshot.data.item1.title;
            selection = snapshot.data.item2;
            count = snapshot.data.item3;
          } else {
            title = '';
            selection = [];
            count = {
              ListTab.NEW: 0,
              ListTab.DUE: 0,
              ListTab.KNOWN: 0,
              ListTab.ALL: 0
            };
          }
          return Scaffold(
              resizeToAvoidBottomPadding: false,
              appBar: _appBar(ctx, _tabBar(ctx, count), title, selection),
              drawer: SideDrawer(),
              body: TabBarView(controller: _tabController, children: [
                _overview(ctx, ListTab.NEW, selection),
                _overview(ctx, ListTab.DUE, selection),
                _overview(ctx, ListTab.KNOWN, selection)
              ]),
              floatingActionButtonLocation:
                  FloatingActionButtonLocation.centerFloat,
              floatingActionButton: _floatingActionButton(ctx));
        });
  }

  Widget _appBar(BuildContext ctx, PreferredSizeWidget tabBar, String title,
      List<String> selection) {
    final actions = <Widget>[];
    if (selection.length == 0) {
      actions.add(IconButton(
        icon: Icon(Icons.search),
        onPressed: () {
          _showVerseSearchSheet(ctx);
        },
      ));
    }
    if (selection.length > 0) {
      actions.add(IconButton(
        icon: Icon(Icons.delete),
        onPressed: () {
          // todo: delete selected verses
        },
      ));
      actions.add(IconButton(
        icon: Icon(Icons.label),
        onPressed: () async {
          await showDialog<int>(
              context: ctx,
              builder: (BuildContext context) =>
                  TagSelectDialog(Provider.of<OverviewBloc>(ctx)));
        },
      ));
    }

    return AppBar(
        title:
            Text(selection.length > 0 ? '${selection.length} selected' : title),
        // todo: i18n
        actions: actions,
        bottom: tabBar);
  }

  Widget _tabBar(BuildContext ctx, Map<ListTab, int> count) {
    final listTabs = <Widget>[
      _tab(ctx, '${L10ns.of(ctx).translate('tabNew')} ${count[ListTab.NEW]}',
          Icons.inbox, ListTab.NEW),
      _tab(ctx, '${L10ns.of(ctx).translate('tabDue')} ${count[ListTab.DUE]}',
          Icons.check_box_outline_blank, ListTab.DUE),
      _tab(
          ctx,
          '${L10ns.of(ctx).translate('tabKnown')} ${count[ListTab.KNOWN]}',
          Icons.check_box, ListTab.KNOWN),
    ];
    return TabBar(
        controller: _tabController,
        tabs: listTabs,
        onTap: (tab) {
/*          if (!_tabController.indexIsChanging) {
            print('show sort dialog for tab $tab');

            showDialog<int>(
                context: ctx,
                builder: (BuildContext context) =>
                    OrderSelectDialog(Provider.of<OverviewBloc>(ctx)));
          }*/
        });
  }

  Widget _tab(BuildContext ctx, String text, IconData iconData, ListTab tab) =>
      StreamBuilder<ListTab>(
          stream: Provider.of<OverviewBloc>(ctx).tab$,
          builder: (context, snapshot) => snapshot.data == tab ? Tab(
                child: PopupMenuButton<ListOrder>(
                    itemBuilder: (BuildContext context) =>
                        <PopupMenuEntry<ListOrder>>[
                          // todo: use https://api.flutter.dev/flutter/material/CheckedPopupMenuItem-class.html
                          const PopupMenuItem<ListOrder>(
                            value: ListOrder.ALPHABETICAL,
                            child: Text('Working a lot harder'),
                          ),
                          const PopupMenuItem<ListOrder>(
                            value: ListOrder.BIBLICAL,
                            child: Text('Being a lot smarter'),
                          ),
                          const PopupMenuItem<ListOrder>(
                            value: ListOrder.CHRONOLOGICAL,
                            child: Text('Being a self-starter'),
                          ),
                          const PopupMenuItem<ListOrder>(
                            value: ListOrder.RANDOM,
                            child: Text('Placed in charge of trading charter'),
                          ),
                        ],
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: <Widget>[
                        Text(text.toUpperCase(),
                            style: TextStyle(
                                fontWeight: FontWeight.w300, fontSize: 10.0)),
                        Container(
                          margin: EdgeInsets.only(bottom: 2.0, top: 2.0),
                          child: Icon(iconData),
                        )
                      ],
                    )),
              ) :
          Tab(
            child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: <Widget>[
                    Text(text.toUpperCase(),
                        style: TextStyle(
                            fontWeight: FontWeight.w300, fontSize: 10.0)),
                    Container(
                      margin: EdgeInsets.only(bottom: 2.0, top: 2.0),
                      child: Icon(iconData),
                    )
                  ],
                ),
          )


      );

  Widget _floatingActionButton(BuildContext ctx) {
    final bloc = Provider.of<OverviewBloc>(ctx);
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
    final bloc = Provider.of<OverviewBloc>(ctx);
    return FloatingActionButton(
      onPressed: () async {
        final id = await Navigator.push(
          ctx,
          CupertinoPageRoute(
              builder: (ctx) => VerseEditPage(
                    verse: VersesCompanion(
                        deckId: moor.Value(bloc.currentDeck.id)),
                  )),
        );
        print('New verse: $id');
        Provider.of<OverviewBloc>(ctx).fetchVerses();
      },
      backgroundColor: Theme.of(ctx).primaryColor,
      child: Icon(
        Icons.add,
        size: 32.0,
        color: Colors.white,
      ),
    );
  }

  Widget _reviewButton(BuildContext ctx) {
    final bloc = Provider.of<OverviewBloc>(ctx);
    return FloatingActionButton(
      onPressed: () {
        bloc.flashcardMode = FlashcardMode.FLIP;
        bloc.setPosition(0);
        Navigator.push(
          ctx,
          MaterialPageRoute(builder: (ctx) => FlashcardPage(bloc))
            ..completed.then((_) => bloc.fetchVerses()),
        );
      },
      backgroundColor: Theme.of(ctx).primaryColor,
      child: Icon(
        RememMeIcons.cards_filled,
        size: 32.0,
        color: Colors.white,
      ),
    );
  }

  Widget _inverseButton(BuildContext ctx) {
    final bloc = Provider.of<OverviewBloc>(ctx);
    final prefs = Provider.of<PreferenceBloc>(ctx);
    return FloatingActionButton(
      onPressed: () {
        Navigator.push(
          ctx,
          MaterialPageRoute(
              builder: (ctx) => Provider<VerseListBloc>(
                  create: (_) =>
                      InverseBloc(bloc.currentList$, ListTab.KNOWN, prefs),
                  dispose: (context, value) => value.dispose(),
                  child: FlashcardPage())),
        );
      },
      backgroundColor: Theme.of(ctx).primaryColor,
      child: Icon(
        RememMeIcons.cards_outline,
        size: 32.0,
        color: Colors.white,
      ),
    );
  }

  Widget _overview(BuildContext ctx, ListTab tab, List<String> selection) {
    final bloc = Provider.of<OverviewBloc>(ctx);
    return StreamBuilder(
      stream: bloc.list$(tab),
      builder: (BuildContext ctx, AsyncSnapshot<List<Verse>> snapshot) {
        return snapshot.hasData
            ? snapshot.data.length > 0
                ? _listWidget(ctx, tab, snapshot.data, selection)
                : Empty()
            : Loading();
      },
    );
  }

  /// Creates a list of tiles, each displaying a verse
  Widget _listWidget(BuildContext ctx, ListTab tab, List<Verse> verses,
      List<String> selection) {
    return ListView.builder(
      itemCount: verses.length,
      itemBuilder: (ctx, itemPosition) {
        Verse verse = verses[itemPosition];
        return OverviewTile(
          verse: verse,
          position: itemPosition,
          selection: selection,
        );
      },
    );
  }

// todo: enter search term in app bar, keep query in bloc/state, clean code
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
                                  Provider.of<OverviewBloc>(ctx).fetchVerses(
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
