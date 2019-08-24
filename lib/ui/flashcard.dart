import 'package:flip_card/flip_card.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/model/verse.dart';

import '../main.dart';

class Flashcard extends StatelessWidget {
  Flashcard({this.verse});
  final Verse verse;
  static const RADIUS = 8.0;

  @override
  Widget build(BuildContext ctx) {
    return FlipCard(
      front: Container(
        decoration: BoxDecoration(
          color: RememMeApp.appColor,
          borderRadius: BorderRadius.all(Radius.circular(RADIUS)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(verse.reference, style: Theme.of(ctx).textTheme.headline),
            Text(verse.topic,
                style: Theme.of(ctx).textTheme.body1),
          ],
        ),      ),
      back: Container(
        decoration: BoxDecoration(
          color: RememMeApp.appColor,
          borderRadius: BorderRadius.all(Radius.circular(RADIUS)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text('Back', style: Theme.of(ctx).textTheme.headline),
            Text(verse.passage,
                style: Theme.of(ctx).textTheme.body1),
          ],
        ),
      ),
    );
  }

}