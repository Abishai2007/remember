import 'package:flip_card/flip_card.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/model/verse.dart';

import '../main.dart';
import 'scaled_text.dart';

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
            ScaledText(verse.reference, style: Theme.of(ctx).textTheme.headline),
            ScaledText(verse.topic, style: Theme.of(ctx).textTheme.body1),
          ],
        ),
      ),
      back: Container(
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
                        ScaledText(verse.passage,
                            style: TextStyle(fontSize: 18.0, height: 1.2, fontWeight: FontWeight.w300),
                        )],
                    ),
                  ))))),
    );
  }
}
