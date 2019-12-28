import 'package:flip_card/flip_card.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/bloc/inverse_bloc.dart';
import 'package:remem_me/bloc/verse_list_bloc.dart';
import 'package:remem_me/database/database.dart';

class Flashcard extends StatelessWidget {
  Flashcard(this.bloc, {this.verse, this.tab, this.position, this.isLast});

  final VerseListBloc bloc;
  final Verse verse;
  final ListTab tab;
  final int position;
  final bool isLast;
  static const RADIUS = 8.0;

  @override
  Widget build(BuildContext ctx) {
    return Column(
      children: <Widget>[
        _buildHints(ctx),
        Expanded(child: _buildCard(ctx))
      ],
    );
  }

  Widget _buildHints(BuildContext ctx) {
    if (bloc.flashcardMode == FlashcardMode.SINGLE) {
      switch (tab) {
        case ListTab.NEW:
          return Row(mainAxisAlignment: MainAxisAlignment.center, children: <Widget>[Icon(Icons.touch_app, color: Colors.white,), Icon(Icons.arrow_forward, color: Colors.white)],);
        case ListTab.DUE:
          return _dismissReview(ctx, _passage(ctx));
        default:
          return _passage(ctx);
      }
    } else {
    }
  }

  Widget _buildCard(BuildContext ctx) {
    if (bloc.flashcardMode == FlashcardMode.SINGLE) {
      switch (tab) {
        case ListTab.NEW:
          return _dismissCommit(ctx, _passage(ctx));
        case ListTab.DUE:
          return _dismissReview(ctx, _passage(ctx));
        default:
          return _passage(ctx);
      }
    } else {
      final key = UniqueKey();
      switch (tab) {
        case ListTab.NEW:
          return FlipCard(
            key: key,
            front: _reference(ctx),
            back: _dismissCommit(ctx, _passage(ctx)),
          );
        case ListTab.DUE:
          return FlipCard(
              key: key,
              front: _reference(ctx),
              back: _dismissReview(ctx, _passage(ctx)));
        default:
          return FlipCard(
              key: key,
              front: _passage(ctx),
              back: _dismissReview(ctx, _reference(ctx)));
      }
    }
  }

  Widget _dismissCommit(BuildContext ctx, Widget contents) {
    return Dismissible(
      // only backside should be dismissible
      key: UniqueKey(),
      direction: DismissDirection.startToEnd,
      background: _backgroundCommit(ctx),
      onDismissed: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          await bloc.commit(verse);
        }
        Navigator.pop(ctx);
      },
      child: contents,
    );
  }

  Dismissible _dismissReview(BuildContext ctx, Widget contents) {
    return Dismissible(
      // only backside should be dismissible
      key: UniqueKey(),
      direction: DismissDirection.horizontal,
      background: _backgroundRemember(ctx),
      secondaryBackground: _backgroundRelearn(ctx),
      onDismissed: (direction) async {
        var isLast = this.isLast;
        if (direction == DismissDirection.startToEnd) {
          await bloc.recall(verse);
        } else {
          await bloc.restart(verse);
          if (bloc is InverseBloc) isLast = false;
        }
        if (bloc.flashcardMode == FlashcardMode.SINGLE || isLast) {
          Navigator.pop(ctx);
        } else {
          bloc.nextPosition();
        }
      },
      child: contents,
    );
  }

  Widget _passage(BuildContext ctx) {
    return Container(
        constraints: BoxConstraints.expand(),
        decoration: BoxDecoration(
          gradient: new LinearGradient(
              colors: [Color(0xFFB30000), Color(0xFFDD1133), Color(0xFF880033)],
              begin: const FractionalOffset(0.0, 0.0),
              end: const FractionalOffset(1.0, 1.0),
              stops: [0.0, 0.5, 1.0],
              tileMode: TileMode.clamp),
          borderRadius: BorderRadius.all(Radius.circular(RADIUS)),
        ),
        child: LayoutBuilder(builder: (BuildContext context, BoxConstraints viewport) => Scrollbar(
            child: SingleChildScrollView(
                child: Container(
                    padding: EdgeInsets.all(16.0),
                    constraints: BoxConstraints(
                      minHeight: viewport.maxHeight,
                    ),
                    child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Text(verse.passage,
                              style:
                                  TextStyle(fontSize: 14, color: Colors.white))
                        ]))))));
  }

  Widget _reference(BuildContext ctx) {
    return Container(
      constraints: BoxConstraints.expand(),
      decoration: BoxDecoration(
        gradient: new LinearGradient(
            colors: [Color(0xFFB30000), Color(0xFFDD1133), Color(0xFF880033)],
            begin: const FractionalOffset(1.0, 0.0),
            end: const FractionalOffset(0.0, 1.0),
            stops: [0.0, 0.5, 1.0],
            tileMode: TileMode.clamp),
        borderRadius: BorderRadius.all(Radius.circular(RADIUS)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Text(verse.reference,
              style: TextStyle(fontSize: 20, color: Colors.white)),
          Text(verse.topic,
              style: TextStyle(fontSize: 14, color: Colors.white)),
        ],
      ),
    );
  }

  Widget _backgroundCommit(BuildContext ctx) {
    return Container(
        alignment: Alignment.centerLeft,
        child: Icon(Icons.launch, size: 64.0, color: Theme.of(ctx).hintColor));
  }

  Container _backgroundRemember(BuildContext ctx) {
    return Container(
        alignment: Alignment.centerLeft,
        child: Icon(Icons.done, size: 64.0, color: Theme.of(ctx).accentColor));
  }

  Container _backgroundRelearn(BuildContext ctx) {
    return Container(
        alignment: Alignment.centerRight,
        child: Icon(
          Icons.clear,
          size: 64.0,
          color: Theme.of(ctx).primaryColor,
        ));
  }
}
