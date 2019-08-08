import 'package:flutter/material.dart';
import 'package:remem_me/model/verse.dart';
import 'package:remem_me/ui/level_indicator.dart';

class StudyListInfo extends StatelessWidget {
  StudyListInfo({this.verse});

  final Verse verse;

  @override
  Widget build(BuildContext context) {
    return Container(
        padding: EdgeInsets.all(8.0),
        child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Column(children: <Widget>[
                Text('Reference', style: Theme.of(context).textTheme.subhead),
                Text('Topic', style: Theme.of(context).textTheme.subtitle)
              ], crossAxisAlignment: CrossAxisAlignment.start),
              Column(children: <Widget>[
                Text('Version', style: Theme.of(context).textTheme.body1),
                Text('Due', style: Theme.of(context).textTheme.caption)
              ], crossAxisAlignment: CrossAxisAlignment.end),
            ]));
  }
}
