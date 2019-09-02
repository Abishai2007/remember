import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/bloc/bloc_provider.dart';
import 'package:remem_me/bloc/overview_bloc.dart';
import 'package:remem_me/model/verse.dart';
import 'package:tuple/tuple.dart';

import 'flashcard.dart';
import 'verse_edit_page.dart';

class FlashcardPage extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return StreamBuilder(
      stream: BlocProvider.of<OverviewBloc>(ctx).currentVerse$,
      builder: (BuildContext ctx,
          AsyncSnapshot<Tuple3<Verse, int, ListTab>> snapshot) {
        return snapshot.hasData
            ? _FlashcardScreen(
                verse: snapshot.data.item1,
                position: snapshot.data.item2,
                tab: snapshot.data.item3)
            : Text('No Data');
      },
    );

    // return _FlashcardScreen();
  }
}

class _FlashcardScreen extends StatelessWidget {
  _FlashcardScreen({this.verse, this.position, this.tab});

  final Verse verse;
  final int position;
  final ListTab tab;

  @override
  Widget build(BuildContext ctx) {
    return Scaffold(
        appBar: AppBar(
          title: Text(verse.reference),
          backgroundColor: Colors.transparent,
          actions: <Widget>[
            IconButton(
              icon: Icon(Icons.edit),
              onPressed: () async {
                final id = await Navigator.push(
                  ctx,
                  CupertinoPageRoute(
                      builder: (ctx) => VerseEditPage(verse: verse)),
                );
                print('Edited verse: $id');
                BlocProvider.of<OverviewBloc>(ctx).fetchVerses();
              },
            )
          ],
        ),
        body: Container(
            margin: EdgeInsets.all(20.0),
            child: _dismissibleCard(ctx, verse, position)));
  }

  _dismissibleCard(BuildContext ctx, Verse verse, int position) {
    final bloc = BlocProvider.of<OverviewBloc>(ctx);
    return Dismissible(
        key: Key(verse.reference),
        background: Container(
            alignment: Alignment.centerLeft,
            child: Icon(
              tab == ListTab.NEW ? Icons.forward : Icons.done,
              size: 64.0,
              color: Theme.of(ctx).accentColor,
            )),
        secondaryBackground: tab == ListTab.NEW
            ? null
            : Container(
                alignment: Alignment.centerRight,
                child: Icon(
                  Icons.clear,
                  size: 64.0,
                  color: Theme.of(ctx).primaryColor,
                )),
        onDismissed: (direction) {
          if (direction == DismissDirection.startToEnd) {
            if (tab == ListTab.NEW) {
              bloc.commit(verse);
            } else {
              bloc.remember(verse);
            }
          } else {
            if (tab != ListTab.NEW) {
              bloc.relearn(verse);
//              bloc.moveToNew(verse);
            }
          }
          Navigator.pop(ctx);
        },
        child: Container(
            constraints: BoxConstraints.expand(),
            child: Flashcard(verse: verse)));
  }
}
