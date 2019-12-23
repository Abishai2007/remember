import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/bloc/bloc_provider.dart';
import 'package:remem_me/bloc/overview_bloc.dart';
import 'package:remem_me/bloc/verse_list_bloc.dart';
import 'package:remem_me/database/database.dart';
import 'package:remem_me/util/date.dart';

import '../l10n.dart';
import 'flashcard_page.dart';

/// Layout for displaying a verse in a list
class OverviewTile extends StatelessWidget {
  OverviewTile({this.verse, this.position, this.selection});

  final Verse verse;
  final int position;
  final List<int> selection;

  @override
  Widget build(BuildContext ctx) {
    final bloc = BlocProvider.of<OverviewBloc>(ctx);
    return GestureDetector(
        onTap: () async {
          if (selection.length == 0) {
            bloc.setPosition(position);
            bloc.flashcardMode = FlashcardMode.SINGLE;
            await Navigator.push(
              ctx,
              MaterialPageRoute(builder: (ctx) => FlashcardPage(bloc)),
            );
            bloc.fetchVerses();
          } else {
            bloc.toggleSelected(verse.id);
          }
        },
        onLongPress: () => bloc.toggleSelected(verse.id),
        child: Container(
            color: _levelColor(ctx, verse.level), // visible in indicator only
            child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  /* Level Indicator */
                  _indicator(ctx, verse.level),
                  Expanded(
                      child: Container(
                          color: selection.contains(verse.id)
                              ? Theme.of(ctx).backgroundColor
                              : Theme.of(ctx).dialogBackgroundColor,
                          child: Column(
                            children: <Widget>[
                              /* Description */
                              _description(ctx, verse),
                              /* Tags */
                              _tags(ctx)
                            ],
                          )))
                ])));
  }

  Widget _tags(BuildContext ctx) {
    final bloc = BlocProvider.of<OverviewBloc>(ctx);
    return StreamBuilder(
        stream: bloc.tagsOfVerse(verse.id),
        builder: (BuildContext context, AsyncSnapshot<List<String>> snapshot) =>
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: snapshot.hasData
                  ? snapshot.data
                      .map((tag) => Container(
                          decoration: BoxDecoration(
                            color: Theme.of(ctx).backgroundColor,
                            borderRadius:
                                BorderRadius.all(Radius.circular(6.0)),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 2.0, horizontal: 6.0),
                          margin: EdgeInsets.only(left: 6.0),
                          child: Text(tag,
                              style: Theme.of(ctx).textTheme.overline)))
                      .toList()
                  : [],
            ));
  }

  Widget _indicator(BuildContext ctx, int level) {
    return Container(
        color: Colors.black12,
        width: level == null ? 0.0 : 16.0,
        child: Center(
            child: Text(level.toString(),
                style: Theme.of(ctx).textTheme.overline)));
  }

  Widget _description(BuildContext ctx, Verse verse) {
    FromToday fromToday = new FromToday(L10ns.of(ctx));
    return Container(
        padding: EdgeInsets.all(16.0),
        child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Column(children: <Widget>[
                Text(verse.reference, style: Theme.of(ctx).textTheme.subhead),
                SizedBox(height: 4.0),
                Text(verse.topic, style: Theme.of(ctx).textTheme.caption)
              ], crossAxisAlignment: CrossAxisAlignment.start),
              Column(children: <Widget>[
                Text(verse.source, style: Theme.of(ctx).textTheme.body1),
                SizedBox(height: 4.0),
                Text(fromToday.format(verse.dueOn),
                    style: Theme.of(ctx).textTheme.caption)
              ], crossAxisAlignment: CrossAxisAlignment.end),
            ]));
  }

  Color _levelColor(BuildContext ctx, int level) {
    return level == null
        ? Colors.transparent
        : Colors.primaries[(3 - level) % (Colors.primaries.length - 2)][900];
    // all colours except brown and blue grey
  }
}
