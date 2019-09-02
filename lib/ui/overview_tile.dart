import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/bloc/bloc_provider.dart';
import 'package:remem_me/bloc/overview_bloc.dart';
import 'package:remem_me/model/verse.dart';
//import 'package:remem_me/ui/verse_edit_page.dart';

import 'flashcard_page.dart';

class OverviewTile extends StatelessWidget {
  OverviewTile({this.verse, this.position});

  final Verse verse;
  final int position;

  @override
  Widget build(BuildContext ctx) {
    final bloc = BlocProvider.of<OverviewBloc>(ctx);
    return GestureDetector(
        onTap: () {
          bloc.setPosition(position);
          Navigator.push(
            ctx,
            MaterialPageRoute(builder: (ctx) => FlashcardPage()),
          );
        },
        child: Container(
            color: _levelColor(ctx, verse.level),
            child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  /* Level indicator */
                  _indicator(ctx, verse.level),
                  Expanded(
                      child: Container(
                          color: Theme.of(ctx).backgroundColor,
                          child: Column(
                            children: <Widget>[
                              /* Description */
                              _description(ctx, verse),
                              Row(
                                /* Labels */
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: <Widget>[
                                  Text('Label1'),
                                  Text('Label2'),
                                  Text('Label3')
                                ],
                              )
                            ],
                          )))
                ])));
  }

  Widget _indicator(BuildContext ctx, int level) {
    return Container(
        color: Colors.black12,
        width: 10,
        child: Center(
            child: Text(level.toString(),
                style: Theme.of(ctx).textTheme.caption)));
  }

  Widget _description(BuildContext ctx, Verse verse) {
    return Container(
        padding: EdgeInsets.all(8.0),
        child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Column(children: <Widget>[
                Text(verse.reference, style: Theme.of(ctx).textTheme.subhead),
                Text(verse.topic, style: Theme.of(ctx).textTheme.subtitle)
              ], crossAxisAlignment: CrossAxisAlignment.start),
              Column(children: <Widget>[
                Text(verse.source, style: Theme.of(ctx).textTheme.body1),
                Text(verse.dueOn.toString(),
                    style: Theme.of(ctx).textTheme.caption)
              ], crossAxisAlignment: CrossAxisAlignment.end),
            ]));
  }

  Color _levelColor(BuildContext ctx, int level) {
    return level == null
        ? Colors.transparent
        : Colors.primaries[(4 - level) % Colors.primaries.length][900];
  }
}
