import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/bloc/bloc_provider.dart';
import 'package:remem_me/bloc/overview_bloc.dart';
import 'package:remem_me/bloc/verse_list_bloc.dart';
import 'package:remem_me/model/verse.dart';
import 'package:remem_me/util/date.dart';

import '../l10n.dart';
import 'flashcard_page.dart';
import 'scaled_text.dart';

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
          bloc.flashcardMode = FlashcardMode.SINGLE;
          Navigator.push(
            ctx,
            MaterialPageRoute(builder: (ctx) => FlashcardPage(bloc)),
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
                                  ScaledText('Label1', style: Theme.of(ctx).textTheme.caption),
                                  ScaledText('Label2', style: Theme.of(ctx).textTheme.caption),
                                  ScaledText('Label3', style: Theme.of(ctx).textTheme.caption),
                                ],
                              )
                            ],
                          )))
                ])));
  }

  Widget _indicator(BuildContext ctx, int level) {
    return Container(
        color: Colors.black12,
        width: level == null ? 0.0 : 16.0,
        child: Center(
            child: ScaledText(level.toString(),
                style: Theme.of(ctx).textTheme.caption)));
  }

  Widget _description(BuildContext ctx, Verse verse) {
    FromToday fromToday = new FromToday(L10ns.of(ctx));
    return Container(
        padding: EdgeInsets.all(16.0),
        child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Column(children: <Widget>[
                ScaledText(verse.reference, style: Theme.of(ctx).textTheme.subtitle),
                SizedBox(height: 4.0),
                ScaledText(verse.topic, style: Theme.of(ctx).textTheme.caption)
              ], crossAxisAlignment: CrossAxisAlignment.start),
              Column(children: <Widget>[
                ScaledText(verse.source, style: Theme.of(ctx).textTheme.body1),
                SizedBox(height: 4.0),
                ScaledText(
                    fromToday.format(verse.dueOn), style: Theme.of(ctx).textTheme.caption)
              ], crossAxisAlignment: CrossAxisAlignment.end),
            ]));
  }

  Color _levelColor(BuildContext ctx, int level) {
    return level == null
        ? Colors.transparent
        : Colors.primaries[(3 - level) % (Colors.primaries.length-2)][900];
    // all colours except brown and blue grey
  }
}
