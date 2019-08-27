import 'package:flutter/material.dart';
import 'package:remem_me/bloc/bloc_provider.dart';
import 'package:remem_me/bloc/overview_bloc.dart';
import 'package:remem_me/model/verse.dart';
import 'package:tuple/tuple.dart';

import 'flashcard.dart';

class FlashcardPage extends StatelessWidget {

  @override
  Widget build(BuildContext ctx) {
    return _FlashcardScreen();
  }
}

class _FlashcardScreen extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return Scaffold(
        appBar: AppBar(
          title: Text("Flashcard"),
          backgroundColor: Colors.transparent,
          actions: <Widget>[],
        ),
        body: Container(
            margin: EdgeInsets.all(20.0),
            child: StreamBuilder(
              stream: BlocProvider.of<OverviewBloc>(ctx).currentVerse$,
              builder: (BuildContext ctx, AsyncSnapshot<Tuple2<Verse, int>> snapshot) {
                return snapshot.hasData
                    ? _dismissibleCard(ctx, snapshot.data.item1, snapshot.data.item2)
                    : Text('No Data');
              },
            )));
  }

  _dismissibleCard(BuildContext ctx, Verse verse, int position) {
    final bloc = BlocProvider.of<OverviewBloc>(ctx);
    return Dismissible(
        key: Key(verse.reference),
        background: Container(
          decoration: BoxDecoration(
            color: Theme.of(ctx).accentColor,
            borderRadius: BorderRadius.all(Radius.circular(Flashcard.RADIUS)),
          ),
        ),
        secondaryBackground: Container(
          decoration: BoxDecoration(
            color: Theme.of(ctx).primaryColor,
            borderRadius: BorderRadius.all(Radius.circular(Flashcard.RADIUS)),
          ),
        ),
        onDismissed: (direction) {
          if (direction == DismissDirection.startToEnd) {
            bloc.commit(verse);
          } else {
            bloc.moveToNew(verse);
          }
          Navigator.pop(ctx);
        },
        child: Container(
            constraints: BoxConstraints.expand(),
            child: Flashcard(verse: verse)));
  }
}
