import 'package:flutter/material.dart';
import 'package:remem_me/bloc/bloc_provider.dart';
import 'package:remem_me/bloc/overview_bloc.dart';
import 'package:remem_me/model/verse.dart';

import '../main.dart';
import 'flip_card.dart';
import 'scaled_text.dart';

class Flashcard extends StatelessWidget {
  Flashcard(
      {this.verse,
      this.tab,
      this.startsWithReference = false,
      this.isFlippable = false});

  // todo: use hasReferenceOnFront

  final Verse verse;
  final ListTab tab;
  final bool startsWithReference;
  final bool isFlippable;
  static const RADIUS = 8.0;

  @override
  Widget build(BuildContext ctx) {
    final bloc = BlocProvider.of<OverviewBloc>(ctx);
    Widget dismissible;
    switch (tab) {
      case ListTab.NEW:
        dismissible = _dismissibleNew(ctx);
        break;
      case ListTab.DUE:
        dismissible = _dismissibleDue(ctx);
        break;
      default:
        dismissible = _passage();
    }
    if (bloc.flashcardMode == FlashcardMode.SINGLE) {
      return dismissible;
    } else {
      return FlipCard(
        // todo: remove callback use on flip card and bloc stram isFrontVisible. not necessary anymore.
          front: _reference(ctx),
          back: dismissible);
    }
  }

  Dismissible _dismissibleNew(BuildContext ctx) {
    final bloc = BlocProvider.of<OverviewBloc>(ctx);
    return Dismissible(
      // only backside should be dismissible
      key: Key(verse.reference),
      direction: DismissDirection.startToEnd,
      background: _backgroundCommit(ctx),
      onDismissed: (direction) {
        if (direction == DismissDirection.startToEnd) {
          bloc.commit(verse);
        }
        Navigator.pop(ctx);
      },
      child: _passage(),
    );
  }

  Dismissible _dismissibleDue(BuildContext ctx) {
    final bloc = BlocProvider.of<OverviewBloc>(ctx);
    return Dismissible(
      // only backside should be dismissible
      key: Key(verse.reference),
      direction: DismissDirection.horizontal,
      background: _backgroundRemember(ctx),
      secondaryBackground: _backgroundRelearn(ctx),
      onDismissed: (direction) {
        if (direction == DismissDirection.startToEnd) {
          bloc.remember(verse);
        } else {
          bloc.relearn(verse);
        }
        if (bloc.flashcardMode == FlashcardMode.SINGLE) {
          Navigator.pop(ctx);
        } else {
          bloc.nextPosition();
        }
      },
      child: _passage(),
    );
  }

  Container _passage() {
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
                            fontWeight: FontWeight.w300),
                      )
                    ],
                  ),
                )))));
  }

  Container _reference(BuildContext ctx) {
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
