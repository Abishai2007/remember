import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/routes.dart';

import '../../l10n.dart';

class NavigationMenu extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return Column(children: [
      ListTile(
        leading: Icon(Icons.trending_up),
        title: Text(L10ns.of(ctx).t8('scores')),
        onTap: () async {
          Navigator.pop(ctx);
          Navigator.pushNamed(
            ctx,
            RememMeRoutes.scores,
          );
        },
      ),
      ListTile(
        leading: Icon(Icons.label),
        title: Text(L10ns.of(ctx).t8('menu_sets')),
        onTap: () async {
          Navigator.pop(ctx);
          Navigator.pushNamed(
            ctx,
            RememMeRoutes.tags,
          );
        },
      ),
      ListTile(
        leading: Icon(Icons.sd_card_alert_rounded),
        title: Text(L10ns.of(ctx).t8('menu_flashcards')),
        onTap: () async {
          Navigator.pop(ctx);
          Navigator.pushNamed(ctx, RememMeRoutes.flashcards,
              arguments: MultiFlashcardRun(
                  verses: (BlocProvider.of<OrderedVersesDueBloc>(ctx).state
                          as OrderSuccess)
                      .verses,
                  box: Box.DUE));
        },
      ),
    ]);
  }
}
