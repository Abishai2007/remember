import 'package:flip_card/flip_card.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/bloc/inverse_bloc.dart';
import 'package:remem_me/bloc/verse_list_bloc.dart';
import 'package:remem_me/database/database.dart';
import 'package:remem_me/util/remem_me_icons_icons.dart';

class Flashcard extends StatelessWidget {
  Flashcard(this.bloc, {this.verse, this.tab, this.position, this.length});

  final VerseListBloc bloc;
  final Verse verse;
  final ListTab tab;
  final int position;
  final int length;
  final cardKey = GlobalKey<FlipCardState>();

  static const RADIUS = 8.0;

  @override
  Widget build(BuildContext ctx) {
    return Column(
      children: <Widget>[
        Expanded(
            child: Container(
                margin: EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 0.0),
                child: _buildCard(ctx))),
        Container(
            margin: EdgeInsets.fromLTRB(16.0, 0.0, 16.0, 0.0),
            child: _buildHints(ctx)),
      ],
    );
  }

  Widget _buildHints(BuildContext ctx) {
    if (bloc.flashcardMode == FlashcardMode.SINGLE) {
      switch (tab) {
        case ListTab.NEW:
          return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox.shrink(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Icon(Icons.touch_app),
                    Icon(Icons.arrow_forward),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    IconButton(
                        icon: Icon(Icons.launch, color: Theme.of(ctx).primaryColor,), onPressed: () {}),
                  ],
                ),
              ]);
        case ListTab.DUE:
          return _hintsReview(ctx);
        default:
          return SizedBox.shrink();
      }
    } else {
      bloc.setFlip(true);
      return StreamBuilder(
          stream: bloc.flip$,
          builder: (BuildContext context, AsyncSnapshot<bool> snapshot) {
            if (snapshot.data == null || !snapshot.data) {
              return _hintsReview(ctx);
            } else {
              return _hintsFlip();
            }
          });
    }
  }

  Row _hintsFlip() {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          IconButton(
            icon: Icon(Icons.flip),
            onPressed: () => cardKey.currentState.toggleCard(),
          )
        ],
      ),
      Text('${position + 1}/$length'),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          IconButton(icon: Icon(Icons.help_outline), onPressed: () {}),
        ],
      ),
    ]);
  }

  Row _hintsReview(BuildContext ctx) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          IconButton(
            icon: Icon(
              Icons.cancel,
              color: Theme.of(ctx).primaryColor,
            ),
            onPressed: () async {
              var isLast = bloc.isLast(position, length);
              await bloc.restart(verse);
              if (bloc is InverseBloc) isLast = false;
              if (bloc.flashcardMode == FlashcardMode.SINGLE || isLast) {
                Navigator.pop(ctx);
              } else {
                bloc.nextPosition();
              }
            },
          )
        ],
      ),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: <Widget>[
        Icon(Icons.arrow_back),
        Icon(Icons.touch_app),
        Icon(Icons.arrow_forward),
      ]),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          IconButton(
              icon: Icon(Icons.check_circle, color: Theme.of(ctx).accentColor),
              onPressed: () async {
                var isLast = bloc.isLast(position, length);
                await bloc.recall(verse);
                if (bloc.flashcardMode == FlashcardMode.SINGLE || isLast) {
                  Navigator.pop(ctx);
                } else {
                  bloc.nextPosition();
                }
              }),
        ],
      ),
    ]);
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
      switch (tab) {
        case ListTab.NEW:
          return FlipCard(
            key: cardKey,
            front: _reference(ctx),
            back: _dismissCommit(ctx, _passage(ctx)),
            onFlipDone: bloc.setFlip,
          );
        case ListTab.DUE:
          return FlipCard(
            key: cardKey,
            front: _reference(ctx),
            back: _dismissReview(ctx, _passage(ctx)),
            onFlipDone: bloc.setFlip,
          );
        default:
          return FlipCard(
            key: cardKey,
            front: _passage(ctx),
            back: _dismissReview(ctx, _reference(ctx)),
            onFlipDone: bloc.setFlip,
          );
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
        var isLast = bloc.isLast(position, length);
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
        child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints viewport) =>
                Scrollbar(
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
                                      style: Theme.of(ctx).textTheme.body1)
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
          Text(verse.reference, style: Theme.of(ctx).textTheme.headline),
          Text(verse.topic, style: Theme.of(ctx).textTheme.body1),
        ],
      ),
    );
  }

  Widget _backgroundCommit(BuildContext ctx) {
    return Container(
        alignment: Alignment.centerRight,
        child: Icon(Icons.launch, size: 64.0));
  }

  Container _backgroundRemember(BuildContext ctx) {
    return Container(
        alignment: Alignment.centerRight, child: Icon(Icons.done, size: 64.0));
  }

  Container _backgroundRelearn(BuildContext ctx) {
    return Container(
        alignment: Alignment.centerLeft,
        child: Icon(
          Icons.clear,
          size: 64.0,
        ));
  }
}
