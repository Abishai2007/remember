import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/selection/selection.dart';
import 'package:remem_me/l10n.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/routes.dart';
import 'package:remem_me/utils/date.dart';

import '../widgets.dart';

/// Layout for displaying a verse in a list
class VerseTile extends StatelessWidget {
  VerseTile({
    @required this.verse,
  });

  final Verse verse;

  @override
  Widget build(BuildContext ctx) {
    // todo: inject SelectionBloc in route
    return BlocBuilder<SelectionBloc, SelectionState>(
        builder: (context, state) {
      return GestureDetector(
          onTap: () {
            if (state.selection.isNotEmpty) {
              _toggleSelected(ctx, state);
            } else {
              final box = BlocProvider.of<OrderedVersesBloc>(ctx).box;
              Navigator.pushNamed(ctx, RememMeRoutes.flashcards,
                  arguments: SingleFlashcardRun(
                    verse: verse,
                    box: box,
                    reverse: box != Box.KNOWN,
                    inverse: box == Box.KNOWN,  // todo: fix known box
                  ));
            }
          },
          onLongPress: () => _toggleSelected(ctx, state),
          child: ListTile(
              tileColor: state.selection.keys.contains(verse.id)
                  ? Theme.of(ctx).selectedRowColor
                  : Theme.of(ctx).scaffoldBackgroundColor,
              leading: SizedBox.fromSize(
                  size: Size.square(48.0),
                  child: VerseBadge(
                    key: UniqueKey(),
                    verse: verse,
                    isSelected: state.selection.keys.contains(verse.id),
                    onSelect: () => _toggleSelected(ctx, state),
                  )),
              title: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    // _indicator(ctx, verse.level),
                    Expanded(
                        child: Column(
                      children: <Widget>[
                        _description(ctx, verse),
                        _tags(ctx, verse),
                        Divider(thickness: 1.0, height: 1.0, color: Theme.of(ctx).backgroundColor)
                      ],
                    ))
                  ])));
    });
  }

  Widget _tags(BuildContext ctx, Verse verse) {
    return Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: verse.tags.values
              .map((tag) => Container(
                  decoration: BoxDecoration(
                    color: Theme.of(ctx).backgroundColor,
                    borderRadius: BorderRadius.only(topLeft: Radius.circular(4.0), topRight: Radius.circular(4.0)),
                  ),
                  padding: EdgeInsets.symmetric(vertical: 2.0, horizontal: 6.0),
                  margin: EdgeInsets.only(left: 6.0),
                  child:
                      Text(tag ?? '', style: Theme.of(ctx).textTheme.overline)))
              .toList(),
        );
  }

  Widget _indicator(BuildContext ctx, int level) {
    return Container(
        color: Colors.black12,
        width: level < 0 ? 0.0 : 16.0,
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
        padding: EdgeInsets.fromLTRB(
            0.0, 16.0, 0.0, verse.tags.isEmpty ? 16.0 : 4.0),
        child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Column(children: <Widget>[
                Text(verse.reference, style: Theme.of(ctx).textTheme.subtitle1),
                SizedBox(height: 4.0),
                Text((verse.topic ?? '') + '   ' + verse.rank.toString(),
                    style: Theme.of(ctx).textTheme.bodyText2)
              ], crossAxisAlignment: CrossAxisAlignment.start),
              Column(children: <Widget>[
                Text(verse.source ?? '',
                    style: Theme.of(ctx).textTheme.bodyText2),
                SizedBox(height: 8.0),
                Text(fromToday.format(verse.due),
                    style: Theme.of(ctx).textTheme.caption)
              ], crossAxisAlignment: CrossAxisAlignment.end),
            ]));
  }

  int _toggleSelected(BuildContext ctx, SelectionState state) {
    final updatedSelection = Map<int, Verse>.of(state.selection);
    if (state.selection.keys.contains(verse.id)) {
      updatedSelection.remove(verse.id);
      BlocProvider.of<SelectionBloc>(ctx)
          .add(SelectionUpdated(updatedSelection));
    } else {
      updatedSelection[verse.id] = verse;
      BlocProvider.of<SelectionBloc>(ctx)
          .add(SelectionUpdated(updatedSelection));
    }
  }
}
