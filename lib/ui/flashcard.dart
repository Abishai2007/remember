import 'package:flip_card/flip_card.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/bloc/inverse_bloc.dart';
import 'package:remem_me/bloc/overview_bloc.dart';
import 'package:remem_me/model/verse.dart';

import '../main.dart';
import 'scaled_text.dart';

class Flashcard extends StatelessWidget {
  Flashcard(this.bloc, {this.verse, this.tab, this.position, this.isLast});

  // todo: use hasReferenceOnFront

  final OverviewBloc bloc;
  final Verse verse;
  final ListTab tab;
  final int position;
  final bool isLast;
  static const RADIUS = 8.0;

  @override
  Widget build(BuildContext ctx) {
    if (bloc.flashcardMode == FlashcardMode.SINGLE) {
      switch (tab) {
        case ListTab.NEW:
          return _dismissCommit(ctx, _passage());
        case ListTab.DUE:
          return _dismissReview(ctx, _passage());
        default:
          return _passage();
      }
    } else {
      final key = UniqueKey();
      // todo: remove callback use on flip card and bloc stream isFrontVisible. not necessary anymore.
      switch (tab) {
        case ListTab.NEW:
          return FlipCard(key: key, front: _reference(ctx), back: _dismissCommit(ctx, _passage()));
        case ListTab.DUE:
          return FlipCard(key: key, front: _reference(ctx), back: _dismissReview(ctx, _passage()));
        default:
          return FlipCard(key: key, front: _passage(), back: _dismissReview(ctx, _reference(ctx)));
      }
    }
  }

  Dismissible _dismissCommit(BuildContext ctx, Widget contents) {
    return Dismissible(
      // only backside should be dismissible
      key: UniqueKey(),
      direction: DismissDirection.startToEnd,
      background: _backgroundCommit(ctx),
      onDismissed: (direction) {
        if (direction == DismissDirection.startToEnd) {
          bloc.commit(verse);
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
          await bloc.remember(verse);
        } else {
          await bloc.relearn(verse);
          if(bloc is InverseBloc) isLast = false;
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

  Widget _passage() {
    return Container(
        constraints: BoxConstraints.expand(),
        decoration: BoxDecoration(
          color: RememMeApp.appColor,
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
                      ScaledText(
                        verse.passage,
                        style: TextStyle(
                            fontSize: 16.0,
                            height: 1.2,
                            fontWeight: FontWeight.w300
                        ))]))))));
  }

  Widget _reference(BuildContext ctx) {
    return Container(
      constraints: BoxConstraints.expand(),
      decoration: BoxDecoration(
        color: RememMeApp.appColor,
        borderRadius: BorderRadius.all(Radius.circular(RADIUS)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          ScaledText(verse.reference, style: Theme.of(ctx).textTheme.headline),
          ScaledText(verse.topic, style: Theme.of(ctx).textTheme.body1),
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
