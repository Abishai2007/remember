import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/dialogs/login_dialog.dart';
import 'package:remem_me/routes.dart';
import 'package:repository_http/repository_http.dart';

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
      BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          if (state is LoginSuccess) {
            return ListTile(
              leading: Icon(Icons.logout),
              title: Text(L10ns.of(ctx).t8('logout')),
              onTap: () {
                BlocProvider.of<AuthBloc>(ctx).add(LoggedOut());
                Navigator.pop(ctx);
              },
            );
          } else {
            return ListTile(
              leading: Icon(Icons.login),
              title: Text(L10ns.of(ctx).t8('login')),
              onTap: () async {
                await showDialog<int>(
                    context: ctx,
                    builder: (BuildContext context) => LoginDialog(
                          onAction: (Map<String, String> credentials) =>
                              BlocProvider.of<AuthBloc>(ctx).add(LoggedIn(
                                  username: credentials['username'],
                                  password: credentials['password'])),
                        ));
                Navigator.pop(ctx);
              },
            );
          }
        },
      ),
    ]);
  }
}
