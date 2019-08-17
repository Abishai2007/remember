import 'package:flutter/material.dart';
import 'package:remem_me/model/verse.dart';

class OverviewTile extends StatelessWidget {
  OverviewTile({this.verse});

  final Verse verse;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.amberAccent,
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
      _indicator(context, 3),
      Expanded(
          child: Container(
            color: Theme.of(context).backgroundColor,
              child: Column(
        children: <Widget>[
          _description(context, verse),
          Row(  // Labels
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[Text('Label1'), Text('Label2'), Text('Label3')],
          )
        ],
      )))
    ]));
  }


  Widget _indicator(BuildContext context, int level) {
    return Container(
        color: Colors.black12,
        width: 10,
        child: Center(
            child: Text(level.toString(),
                style: Theme.of(context).textTheme.caption))
    );
  }

  Widget _description(BuildContext context, Verse verse) {
    return Container(
        padding: EdgeInsets.all(8.0),
        child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Column(children: <Widget>[
                Text(verse.reference, style: Theme.of(context).textTheme.subhead),
                Text(verse.topic, style: Theme.of(context).textTheme.subtitle)
              ], crossAxisAlignment: CrossAxisAlignment.start),
              Column(children: <Widget>[
                Text(verse.source, style: Theme.of(context).textTheme.body1),
                Text('Due', style: Theme.of(context).textTheme.caption)
              ], crossAxisAlignment: CrossAxisAlignment.end),
            ]));
  }
}
