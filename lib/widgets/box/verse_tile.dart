import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/l10n.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/routes.dart';
import 'package:remem_me/services/verse_service.dart';
import 'package:remem_me/utils/date.dart';
import 'package:repository_core/repository_core.dart';

/// Layout for displaying a verse in a list
class VerseTile<T extends OrderedVersesBloc> extends StatelessWidget {
  VerseTile({@required this.verse, @required this.index,});

  final Verse verse;
  final int index;

  @override
  Widget build(BuildContext ctx) {
    final selection = (BlocProvider.of<T>(ctx).state as OrderSuccess).selection;
    return GestureDetector(
        onTap: () {
          if (selection.length == 0) {
            Navigator.pushNamed(ctx, RememMeRoutes.flashcards,
                arguments: MultiFlashcardRun(
                    verses: (BlocProvider
                        .of<OrderedVersesDueBloc>(ctx)
                        .state
                    as OrderSuccess)
                        .verses,
                    box: Box.KNOWN));
          } else {
            _toggleSelected(ctx);
          }
        },
        onLongPress: () => _toggleSelected(ctx),
        child: Container(
            color: VerseService().color(verse.level), // visible in indicator only
            child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  /* Level Indicator */
                  _indicator(ctx, verse.level),
                  Expanded(
                      child: Container(
                          color: selection.contains(verse.id)
                              ? Theme
                              .of(ctx)
                              .backgroundColor
                              : Theme
                              .of(ctx)
                              .dialogBackgroundColor,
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
    return Text('Tags go here');
    /*final bloc = Provider.of<OverviewBloc>(ctx);
    return StreamBuilder(
        stream: bloc.tagsOfVerse(verse.id),
        builder: (BuildContext context, AsyncSnapshot<List<String>> snapshot) =>
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: snapshot.hasData
                  ? snapshot.data
                  .map((tag) =>
                  Container(
                      decoration: BoxDecoration(
                        color: Theme
                            .of(ctx)
                            .backgroundColor,
                        borderRadius:
                        BorderRadius.all(Radius.circular(6.0)),
                      ),
                      padding: EdgeInsets.symmetric(
                          vertical: 2.0, horizontal: 6.0),
                      margin: EdgeInsets.only(left: 6.0),
                      child: Text(tag,
                          style: Theme
                              .of(ctx)
                              .textTheme
                              .overline)))
                  .toList()
                  : [],
            ));*/
  }

  Widget _indicator(BuildContext ctx, int level) {
    return Container(
        color: Colors.black12,
        width: level == null ? 0.0 : 16.0,
        child: Center(
            child: Text(level.toString(),
                style: TextStyle(
                    color: Colors.white54,
                    fontSize: 10.0,
                    fontWeight: FontWeight.w300))));
  }

  Widget _description(BuildContext ctx, Verse verse) {
    FromToday fromToday = new FromToday(L10ns.of(ctx));
    return Container(
        padding: EdgeInsets.all(16.0),
        child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Column(children: <Widget>[
                Text(verse.reference, style: Theme
                    .of(ctx)
                    .textTheme
                    .subhead),
                SizedBox(height: 4.0),
                Text(verse.topic ?? '', style: Theme
                    .of(ctx)
                    .textTheme
                    .caption)
              ], crossAxisAlignment: CrossAxisAlignment.start),
              Column(children: <Widget>[
                Text(verse.source ?? '', style: Theme
                    .of(ctx)
                    .textTheme
                    .body1),
                SizedBox(height: 4.0),
                Text(fromToday.format(verse.due),
                    style: Theme
                        .of(ctx)
                        .textTheme
                        .caption)
              ], crossAxisAlignment: CrossAxisAlignment.end),
            ]));
  }

  int _toggleSelected(BuildContext ctx) {
    final selection = (BlocProvider.of<T>(ctx).state as OrderSuccess).selection;
    if (selection.contains(index)) {
      BlocProvider.of<T>(ctx).add(SelectionUpdated(selection.where((int i) => i != index)));
    } else {
      BlocProvider.of<T>(ctx).add(SelectionUpdated(selection + [index]));
    }
  }
}
