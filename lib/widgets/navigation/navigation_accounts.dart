import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/entities/entities.dart';
import 'package:remem_me/routers/routers.dart';
import 'package:remem_me/services/legacy_service.dart';
import 'package:remem_me/utils/build_context.dart';
import 'package:remem_me/widgets/navigation/navigation.dart';
import 'package:remem_me/widgets/user/user.dart';
import 'package:repository/repository.dart';

class NavigationAccounts extends StatelessWidget implements Navigation {
  final bool poppable;

  const NavigationAccounts({Key? key, this.poppable = true}) : super(key: key);

  @override
  Widget build(BuildContext ctx) {
    final nav = BlocProvider.of<NavigationCubit>(ctx);
    return BlocBuilder<AccountsBloc, EntitiesState<AccountEntity>>(
        builder: (context, state) {
      final tiles = [
        if (state is EntitiesLoadSuccess<AccountEntity>) ...[
          ...state.entities.map((AccountEntity account) => ListTile(
                leading: Icon(Icons.folder_shared_rounded),
                title: Text(account.name),
                selected: currentAccount(ctx)!.id == account.id,
                onTap: () {
                  (BlocProvider.of<AccountsBloc>(context))
                      .add(AccountSelected(account));
                  nav.go(HomePath());
                  if (poppable) Navigator.pop(ctx);
                },
              )),
          ListTile(
            leading: Icon(Icons.drive_folder_upload),
            title: Text(L10n.of(ctx)!.t8('Account.attach')),
            onTap: () {
              _attachAccount(ctx);
            },
          ),
          ListTile(
            leading: Icon(Icons.add),
            title: Text(L10n.of(ctx)!.t8('Account.create')),
            selected: nav.state is AccountCreatePath,
            onTap: () async {
              nav.go(AccountCreatePath());
              if (poppable) Navigator.pop(ctx);
            },
          ),
          if (kIsWeb)
            ListTile(
              leading: Icon(Icons.restore_from_trash_rounded),
              title: Text(L10n.of(ctx)!.t8('Account.restore')),
              selected: nav.state is AccountBinPath,
              onTap: () async {
                nav.go(AccountBinPath());
                if (poppable) Navigator.pop(ctx);
              },
            )
        ],
        BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            if (state is LoginSuccess) {
              return ListTile(
                leading: Icon(Icons.logout),
                title: Text(L10n.of(ctx)!.t8('Auth.logout')),
                onTap: () {
                  if (kIsWeb) {
                    BlocProvider.of<AuthBloc>(context).add(LoggedOut());
                  } else {
                    BlocProvider.of<ReplicationBloc>(context)
                        .add(RplLoggedOut());
                  }
                  nav.go(HomePath());
                  if (poppable) Navigator.pop(ctx);
                },
              );
            } else {
              return ListTile(
                leading: Icon(Icons.login_rounded),
                title: Text(L10n.of(ctx)!.t8('Auth.login')),
                onTap: () {
                  nav.go(HomePath());
                  if (poppable) Navigator.pop(ctx);
                },
              );
            }
          },
        )
      ];
      return Column(children: tiles);
    });
  }

  Future<void> _attachAccount(BuildContext ctx) async {
    Map<String, String> initialCredentials = const {};
    Map<String, List<String>>? errors = const {};
    while (errors != null) {
      errors = await (showDialog<Map<String, List<String>>>(
          barrierDismissible: false,
          context: ctx,
          builder: (BuildContext context) => Dialog(
                  child: UserForm(
                initialValues: initialCredentials,
                errors: errors,
                hasRepeatPassword: false,
                hasEmailAsUsername: false,
                titleL10nKey: 'User.login.title',
                submitL10nKey: 'User.login.submit',
                onCancel: () => Navigator.of(ctx, rootNavigator: true).pop(),
                onSubmit: (Map<String, String> credentials) async {
                  initialCredentials = credentials;
                  try {
                    final account = await LegacyService().attachAccount(
                        name: credentials['name'],
                        password: credentials['password']);
                    BlocProvider.of<AccountsBloc>(ctx).add(
                        // todo: Looking up a deactivated widget's ancestor is unsafe.
                        EntitiesAdded<AccountEntity>([account],
                            persist: false));
                    Navigator.of(ctx, rootNavigator: true).pop();
                  } on MessageException catch (e) {
                    Navigator.of(ctx, rootNavigator: true).pop(e.messages);
                  }
                },
              ))));
    }
  }
}
