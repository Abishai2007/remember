import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/dialogs/login_dialog.dart';
import 'package:remem_me/routes.dart';
import 'package:remem_me/widgets/user/user.dart';
import 'package:repository_http/repository_http.dart';

class NavigationMenu extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return Column(children: [
      ListTile(
        leading: Icon(Icons.style_rounded),
        title: Text('Styles'),
        onTap: () async {
          Navigator.pop(ctx);
          Navigator.pushNamed(
            ctx,
            RememMeRoutes.styles,
          );
        },
      ),
      ListTile(
        leading: Icon(Icons.dashboard_customize),
        title: Text(L10n.of(ctx).t8('menu_collections')),
        onTap: () async {
          Navigator.pop(ctx);
          Navigator.pushNamed(
            ctx,
            RememMeRoutes.collections,
          );
        },
      ),
      ListTile(
        leading: Icon(Icons.trending_up_rounded),
        title: Text(L10n.of(ctx).t8('scores')),
        onTap: () async {
          Navigator.pop(ctx);
          Navigator.pushNamed(
            ctx,
            RememMeRoutes.scores,
          );
        },
      ),
      ListTile(
        leading: Icon(Icons.folder_shared_rounded),
        title: Text(L10n.of(ctx).t8('menu_account')),
        onTap: () async {
          await Navigator.pushNamed(ctx, RememMeRoutes.editAccount,
              arguments: (BlocProvider.of<AccountsBloc>(ctx).state
                      as AccountsLoadSuccess)
                  .currentAccount);
          Navigator.pop(ctx);
        },
      ),
      BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          if (state is LoginSuccess) {
            return ListTile(
              leading: Icon(Icons.logout),
              title: Text(L10n.of(ctx).t8('auth_logout')),
              onTap: () {
                BlocProvider.of<AuthBloc>(ctx).add(LoggedOut());
                Navigator.pop(ctx);
              },
            );
          } else {
            return ListTile(
              leading: Icon(Icons.login_rounded),
              title: Text(L10n.of(ctx).t8('auth_login')),
              onTap: () async {
                await showDialog<int>(
                    context: ctx,
                    builder: (BuildContext context) => UserForm(
                      errors: state is LoginFailure ? state.messages : const {},
                      initialEmail:
                      state is AuthMessageState ? state.credentials['email'] : null,
                      initialPassword: state is AuthMessageState
                          ? state.credentials['password']
                          : null,
                      repeatPassword: false,
                      titleL10nKey: 'User.login.title',
                      submitL10nKey: 'User.login.submit',
                      onSubmit:  (Map<String, String> credentials) =>
                              BlocProvider.of<AuthBloc>(ctx).add(LoggedIn(
                                  email: credentials['username'],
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
