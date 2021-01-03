import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/l10n.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/routes.dart';
import 'package:remem_me/widgets/widgets.dart';

class BoxFab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TabBloc, Box>(builder: (BuildContext ctx, Box state) {
      switch (state) {
        case Box.NEW:
          return _addButton(ctx);
        case Box.DUE:
          return _reviewButton(ctx);
        case Box.KNOWN:
          return _inverseButton(ctx);
        case Box.ALL:
          // TODO: SpeedDial? https://pub.dev/packages/flutter_speed_dial
          break;
      }
      return FloatingActionButton(
        onPressed: () {},
      );
    });
  }

  Widget _addButton(BuildContext ctx) {
    return FloatingActionButton(
      onPressed: () {
        Navigator.pushNamed(ctx, RememMeRoutes.addVerse);
      },
      backgroundColor: Theme.of(ctx).primaryColor,
      child: Icon(
        Icons.add,
        color: Colors.white,
      ),
      tooltip: L10ns.of(ctx).t8('menu_add'),
    );
  }

  Widget _reviewButton(BuildContext ctx) {
    return FloatingActionButton(
      onPressed: () {
        Navigator.pushNamed(ctx, RememMeRoutes.flashcards,
            arguments: MultiFlashcardRun(
                inverse: false,
                revealing: 1,
                verses: [
                  ...(BlocProvider.of<OrderedVersesDueBloc>(ctx).state
                          as OrderSuccess)
                      .verses
                ],
                box: Box.DUE));
      },
      backgroundColor: Theme.of(ctx).primaryColor,
      child: SvgAsset(
        'cards_filled',
        height: 20,
      ),
    );
  }

  Widget _inverseButton(BuildContext ctx) {
    return FloatingActionButton(
      onPressed: () {
        Navigator.pushNamed(ctx, RememMeRoutes.flashcards,
            arguments: MultiFlashcardRun(
                inverse: true,
                verses: [
                  ...(BlocProvider.of<OrderedVersesKnownBloc>(ctx).state
                          as OrderSuccess)
                      .verses
                ],
                box: Box.KNOWN));
      },
      backgroundColor: Theme.of(ctx).primaryColor,
      child: SvgAsset(
        'cards_outline',
        height: 20,
      ),
    );
  }
}
