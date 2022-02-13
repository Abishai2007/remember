import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/routers/routers.dart';
import 'package:remem_me/utils/build_context.dart';
import 'package:remem_me/widgets/settings/reminder_setting.dart';
import 'package:repository/repository.dart';

class NavigationMenu extends StatelessWidget {
  final bool poppable;

  const NavigationMenu({Key? key, this.poppable = false})
      : super(key: key);

  @override
  Widget build(BuildContext ctx) {
    final nav = BlocProvider.of<NavigationCubit>(ctx);
    return BlocBuilder<NavigationCubit, AppRoutePath>(
        builder: (BuildContext ctx, state) {
          final auth = BlocProvider.of<AuthBloc>(ctx).state;
      return Column(children: [
        if(auth is! LoginSuccess) ListTile(
            leading: Icon(Icons.login_rounded),
            title: Text(L10n.of(ctx).t8('Auth.login')),
            onTap: () {
              nav.go(HomePath());
              if (poppable) Navigator.pop(ctx);
            }),
        if(auth is LoginSuccess) ListTile(
          leading: Icon(Icons.home_rounded),
          title: Text(L10n.of(ctx).t8('Verses.title')),
          selected: state is HomePath,
          onTap: () async {
            nav.go(HomePath());
            if (poppable) Navigator.pop(ctx);
          },
        ),
        if(auth is LoginSuccess) ListTile(
          leading: Icon(Icons.new_label_rounded),
          title: Text(L10n.of(ctx).t8('Tags.edit')),
          selected: state is TagsPath,
          onTap: () async {
            nav.go(TagsPath());
            if (poppable) Navigator.pop(ctx);
          },
        ),
        ListTile(
          leading: Icon(Icons.collections_bookmark_rounded),
          title: Text(L10n.of(ctx).t8('Collections.title')),
          selected: state is CollectionsPath,
          onTap: () async {
            nav.go(CollectionsPath());
            if (poppable) Navigator.pop(ctx);
          },
        ),
        if(auth is LoginSuccess) ListTile(
          leading: Icon(Icons.trending_up_rounded),
          title: Text(L10n.of(ctx).t8('Scores.title')),
          selected: state is ScoresPath,
          onTap: () async {
            if (poppable) Navigator.pop(ctx);
            //beamToNamed(AppLocation.scores);
            nav.go(ScoresPath());
          },
        ),
        if(auth is LoginSuccess) ListTile(
          leading: Icon(Icons.folder_shared_rounded),
          title: Text(L10n.of(ctx).t8('Account.title')),
          selected: state is AccountEditPath,
          onTap: () {
            nav.go(AccountEditPath(currentAccount(ctx)!.id));
            if (poppable) Navigator.pop(ctx);
          },
        ),
        if (auth is LoginSuccess && kIsWeb)
          ListTile(
            leading: Icon(Icons.restore_from_trash_rounded),
            title: Text(L10n.of(ctx).t8('Verses.restore')),
            selected: state is VerseBinPath,
            onTap: () async {
              nav.go(VerseBinPath());
              if (poppable) Navigator.pop(ctx);
            },
          ),
        if (!kIsWeb) ReminderSetting(),
        ListTile(
          leading: Icon(Icons.info_outline_rounded),
          title: Text(L10n.of(ctx).t8('Documentation.title')),
          onTap: launchDocumentation(ctx),
        ),

        if(auth is LoginSuccess) ListTile(
            leading: Icon(Icons.logout),
            title: Text(L10n.of(ctx).t8('Auth.logout')),
            onTap: () {
              _logOut(ctx);
              if (poppable) Navigator.pop(ctx);
            }),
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
      ]);
    });
  }

  void _logOut(BuildContext ctx) {
    if (kIsWeb) {
      BlocProvider.of<AuthBloc>(ctx).add(LoggedOut());
    } else {
      BlocProvider.of<ReplicationBloc>(ctx).add(RplLoggedOut());
    }
    BlocProvider.of<NavigationCubit>(ctx).go(HomePath());
  }
}
