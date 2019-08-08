import 'package:flutter/material.dart';
import 'package:remem_me/model/verse.dart';
import 'package:remem_me/ui/level_indicator.dart';
import 'package:remem_me/ui/study_list_info.dart';

class StudyListItem extends StatelessWidget {
  StudyListItem({this.verse});

  final Verse verse;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.amberAccent,
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
      LevelIndicator(level: 3),
      Expanded(
          child: Container(
            color: Theme.of(context).backgroundColor,
              child: Column(
        children: <Widget>[
          StudyListInfo(verse: verse),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[Text('Label1'), Text('Label2'), Text('Label3')],
          )
        ],
      )))
    ]));
  }
}
