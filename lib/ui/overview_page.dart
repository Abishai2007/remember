import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:remem_me/bloc/bloc_provider.dart';
import 'package:remem_me/bloc/overview_bloc.dart';
import 'package:remem_me/model/verse.dart';
import 'package:remem_me/ui/overview_tile.dart';
import 'package:remem_me/ui/verse_edit_page.dart';

class OverviewPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
        bloc: OverviewBloc(), child: _OverviewScreen(title: 'My Verse List'));
  }
}

class _OverviewScreen extends StatelessWidget {
  _OverviewScreen({Key key, this.title}) : super(key: key);

  final String title;

  //Allows Verse card to be dismissable horizontally
  final DismissDirection _dismissDirection = DismissDirection.horizontal;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
        length: 2,
        child: Scaffold(
            resizeToAvoidBottomPadding: false,
            body:
                TabBarView(children: [_overview(context), _overview(context)]),
            appBar: _appBar(context),
            floatingActionButtonLocation:
                FloatingActionButtonLocation.centerDocked,
            floatingActionButton: _floatingButton(context)));
  }

  Widget _floatingButton(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 25),
      child: FloatingActionButton(
        elevation: 5.0,
        onPressed: () {
          Navigator.push(
            context,
            CupertinoPageRoute(builder: (context) => VerseEditPage()),
          );
//              _showAddVerseSheet(context);
        },
        backgroundColor: Colors.white,
        child: Icon(
          Icons.add,
          size: 32,
          color: Colors.indigoAccent,
        ),
      ),
    );
  }

  Widget _appBar(BuildContext context) {
    return AppBar(
      title: Text("Verse"),
      leading: IconButton(
          icon: Icon(Icons.menu),
          onPressed: () {
            //just re-pull UI for testing purposes
            BlocProvider.of<OverviewBloc>(context).fetchVerses();
          }),
      actions: <Widget>[
        IconButton(
          icon: Icon(Icons.search),
          onPressed: () {
            _showVerseSearchSheet(context);
          },
        )
      ],
      bottom: TabBar(
        tabs: [Tab(text: 'New'), Tab(text: 'Due')]
      )
    );
  }

  Widget _overview(BuildContext context) {
    return StreamBuilder(
      stream: BlocProvider.of<OverviewBloc>(context).verseList$,
      builder: (BuildContext context, AsyncSnapshot<List<Verse>> snapshot) {
        return snapshot.hasData
            ? snapshot.data.length > 0
                ? _listWidget(context, snapshot)
                : _emptyWidget()
            : _loadingWidget(context);
      },
    );
  }

  Widget _listWidget(
      BuildContext context, AsyncSnapshot<List<Verse>> snapshot) {
    return ListView.builder(
      itemCount: snapshot.data.length,
      itemBuilder: (context, itemPosition) {
        Verse verse = snapshot.data[itemPosition];
        return OverviewTile(verse: verse);
      },
    );
  }

  Widget _loadingWidget(BuildContext context) {
    BlocProvider.of<OverviewBloc>(context).fetchVerses();
    return Container(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            CircularProgressIndicator(),
            Text("Loading...",
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w500))
          ],
        ),
      ),
    );
  }

  Widget _emptyWidget() {
    return Container(
      child: Text(
        "Start adding Verse...",
        style: TextStyle(fontSize: 19, fontWeight: FontWeight.w500),
      ),
    );
  }

  void _showVerseSearchSheet(BuildContext context) {
    final _verseSearchDescriptionFormController = TextEditingController();
    showModalBottomSheet(
        context: context,
        builder: (builder) {
          return new Padding(
            padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom),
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
                                  BlocProvider.of<OverviewBloc>(context)
                                      .fetchVerses(
                                          query:
                                              _verseSearchDescriptionFormController
                                                  .value.text);
                                  //dismisses the bottomsheet
                                  Navigator.pop(context);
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
