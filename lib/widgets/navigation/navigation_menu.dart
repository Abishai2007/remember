import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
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
        leading: Icon(Icons.login),
        title: Text(L10ns.of(ctx).t8('login')),
        onTap: () async {
          Navigator.pop(ctx);
          Navigator.pushNamed(
            ctx,
            RememMeRoutes.tags,
          );
        },
      ),
    ]);
  }
}
