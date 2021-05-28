import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/utils/color.dart';

class TextPane extends StatelessWidget {
  final styleUnderline = TextStyle(
    decoration: TextDecoration.underline,
    decorationThickness: 8.0,
    decorationColor: Flat.amber,
  );

  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: EdgeInsets.all(16.0),
        child: DefaultTextStyle(
            style: Theme.of(context)
                .textTheme
                .bodyText2
                .copyWith(fontSize: 18.0, height: 2.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
              Wrap(
                spacing: 8.0, // gap between adjacent chips
                runSpacing: 2.0, // gap between lines
                children: <Widget>[
                  plain('blur:'),
                  blur('blur'),
                  plain('blurShow:'),
                  blurShow('blurShow'),
                  plain('line:'),
                  line('line'),
                  plain('lineShow:'),
                  lineShow('lineShow'),
                  plain('initial:'),
                  initial('initial'),
                  plain('initialLine:'),
                  initialLine('initialLine')
                ],
              ),
              Wrap(
                spacing: 8.0, // gap between adjacent chips
                runSpacing: 2.0, // gap between lines
                children: <Widget>[
                  plain('Next paragraph'),
                  plain('blur:'),
                  blur('blur'),
                  plain('blurShow:'),
                  blurShow('blurShow'),
                  plain('line:'),
                  line('line'),
                  plain('lineShow:'),
                  lineShow('lineShow'),
                  plain('initial:'),
                  initial('initial'),
                  plain('initialLine:'),
                  initialLine('initialLine')
                ],
              ),
            ])));
  }

  Widget plain(String word) {
    return Text(word);
  }

  Widget blur(String word) {
    return ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: 4.0, sigmaY: 4.0),
        child: Text(word));
  }

  Widget blurShow(String word) {
    return Stack(children: [
      blur(word),
      Text(word),
    ]);
  }

  Widget line(String word) {
    return Text(
      word,
      style: styleUnderline.copyWith(color: Colors.transparent),
    );
  }

  Widget lineShow(String word) {
    return Stack(children: [
      Text(word, style: styleUnderline.copyWith(color: Colors.transparent)),
      Text(word)
    ]);
  }

  Widget initial(String word) {
    return lineShow(word.substring(0, 1));
  }

  Widget initialLine(String word) {
    return Stack(children: [
      Text(word, style: styleUnderline.copyWith(color: Colors.transparent)),
      Text(word.substring(0, 1))
    ]);
  }
}
