import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/entities/entities.dart';
import 'package:remem_me/services/legacy_service.dart';
import 'package:remem_me/widgets/user/user.dart';
import 'package:repository_core/repository_core.dart';

import '../../routes.dart';

class NavigationAccounts extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return BlocBuilder<AccountsBloc, EntitiesState<AccountEntity>>(
        builder: (context, state) {
      if (state is EntitiesLoadSuccess<AccountEntity>) {
        final tiles = state.entities
            .map((AccountEntity account) => ListTile(
                  leading: Icon(Icons.folder_shared_rounded),
                  title: Text(account.name),
                  onTap: () {
                    (BlocProvider.of<AccountsBloc>(context))
                        .add(AccountSelected(account));
                    Navigator.pop(ctx);
                  },
                ))
            .toList();
        tiles.add(ListTile(
          leading: Icon(Icons.drive_folder_upload),
          title: Text(L10n.of(ctx).t8('Account.add')),
          onTap: () async {
            await _attachAccount(ctx);
            Navigator.pop(ctx);
          },
        ));
        tiles.add(ListTile(
          leading: Icon(Icons.add),
          title: Text(L10n.of(ctx).t8('Account.create')),
          onTap: () async {
            await Navigator.pushNamed(ctx, RememMeRoutes.addAccount);
            Navigator.pop(ctx);
          },
        ));
        return Column(children: tiles);
      } else {
        return SizedBox.shrink();
      }
    });
  }
}


_attachAccount(BuildContext ctx) async {
  Map<String, String> initialCredentials = const {};
  while(initialCredentials != null) {
    await showDialog<int>(
        context: ctx,
        builder: (BuildContext context) =>
            UserForm(
              initial: initialCredentials,
              errors: const {},
              repeatPassword: false,
              emailAsUsername: false,
              titleL10nKey: 'User.login.title',
              submitL10nKey: 'User.login.submit',
              onSubmit: (Map<String, String> credentials) async {
                try {
                  final account = await LegacyService().attachAccount(
                      name: credentials['name'],
                      password: credentials['password']);
                  BlocProvider.of<AccountsBloc>(ctx).add(
                      EntitiesAdded<AccountEntity>([account]));
                  initialCredentials = null;
                } on ValidationException catch (e) {
                  initialCredentials = credentials;
                }
                Navigator.pop(ctx);
              },
            ));
  }
}
