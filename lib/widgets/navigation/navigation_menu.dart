import 'package:beamer/beamer.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/beamer/beamer.dart';
import 'package:remem_me/blocs/navigation/navigation.dart';
import 'package:remem_me/routers/routers.dart';
import 'package:remem_me/utils/build_context.dart';
import 'package:remem_me/widgets/user/user.dart';
import 'package:repository_http/repository_http.dart';

import '../../beamer/app_location.dart';
import 'navigation.dart';

class NavigationMenu extends StatelessWidget {
  final bool? poppable;
  final NavigationCubit nav;

  const NavigationMenu(
      {Key? key, this.poppable, required this.nav})
      : super(key: key);

  @override
  Widget build(BuildContext ctx) {
    return Column(children: [
      ListTile(
        leading: Icon(Icons.home_rounded),
        title: Text(L10n.of(ctx)!.t8('Verses.title')!),
        selected: nav.state is HomePath,
        onTap: () async {
          nav.go(HomePath());
          if (poppable!) Navigator.pop(ctx);
        },
      ),
      ListTile(
        leading: Icon(Icons.new_label_rounded),
        title: Text(L10n.of(ctx)!.t8('Tags.edit')!),
        selected: nav.state is TagsPath,
        onTap: () async {
          nav.go(TagsPath());
          if(poppable!) Navigator.pop(ctx);
        },
      ),
      ListTile(
        leading: Icon(Icons.public_rounded),
        title: Text(L10n.of(ctx)!.t8('Collections.search')!),
        selected: nav.state is CollectionsPath,
        onTap: () async {
          nav.go(CollectionsPath());
          if (poppable!) Navigator.pop(ctx);
        },
      ),
      ListTile(
        leading: Icon(Icons.grid_view_rounded),
        title: Text(L10n.of(ctx)!.t8('Decks.edit')!),
        onTap: () async {
          if (poppable!) Navigator.pop(ctx);
          beamToNamed(AppLocation.decks);
        },
      ),
      ListTile(
        leading: Icon(Icons.trending_up_rounded),
        title: Text(L10n.of(ctx)!.t8('Scores.title')!),
        selected: nav.state is ScoresPath,
        onTap: () async {
          if (poppable!) Navigator.pop(ctx);
          //beamToNamed(AppLocation.scores);
          nav.go(ScoresPath());
        },
      ),
      ListTile(
        leading: Icon(Icons.folder_shared_rounded),
        title: Text(L10n.of(ctx)!.t8('Account.title')!),
        selected: nav.state is AccountPath,
        onTap: () {
          //beamToNamed(AppLocation.accountEdit, data: currentAccount(ctx));
          nav.go(AccountPath());
          if (poppable!) Navigator.pop(ctx);
        },
      ),
      ListTile(
        leading: Icon(Icons.restore_from_trash_rounded),
        title: Text(L10n.of(ctx)!.t8('Verses.restore')!),
        onTap: () async {
          beamToNamed(AppLocation.verseBin, data: currentAccount(ctx));
          if (poppable!) Navigator.pop(ctx);
        },
      ),
      ListTile(
        leading: Icon(Icons.info_outline_rounded),
        title: Text(L10n.of(ctx)!.t8('Documentation.title')!),
        onTap: launchDocumentation(ctx),
      ),
      /* ListTile(
        leading: Icon(Icons.style_rounded),
        title: Text('Styles'),
        onTap: () async {
          if(popping!) Navigator.pop(ctx);
          Navigator.pushNamed(
            ctx,
            AppRoutes.styles,
          );
        },
      ), */
      BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          if (state is LoginSuccess) {
            return ListTile(
              leading: Icon(Icons.logout),
              title: Text(L10n.of(ctx)!.t8('Auth.logout')!),
              onTap: () {
                BlocProvider.of<AuthBloc>(context).add(LoggedOut());
                if (poppable!) Navigator.pop(ctx);
              },
            );
          } else {
            return ListTile(
              leading: Icon(Icons.login_rounded),
              title: Text(L10n.of(ctx)!.t8('Auth.login')!),
              onTap: () async {
                await showDialog<int>(
                    context: ctx,
                    builder: (BuildContext context) => Dialog(
                        child: UserForm(
                            errors: state is LoginFailure
                                ? state.messages
                                : const {},
                            initialValues: state is AuthMessageState
                                ? {
                                    'email': state.credentials['email'],
                                    'password': state.credentials['password']
                                  }
                                : const {},
                            hasRepeatPassword: false,
                            titleL10nKey: 'User.login.title',
                            submitL10nKey: 'User.login.submit',
                            onCancel: () => Navigator.of(ctx).pop(),
                            onSubmit: (Map<String, String> credentials) {
                              BlocProvider.of<AuthBloc>(ctx).add(LoggedIn(
                                  email: credentials['email']!,
                                  password: credentials['password']!));
                              Navigator.pop(ctx);
                            })));
                if (poppable!) Navigator.pop(ctx);
              },
            );
          }
        },
      ),
    ]);
  }

  get beamToNamed {
    return appBeamer.currentState!.routerDelegate.beamToNamed;
  }
}
