import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/entities/entities.dart';
import 'package:remem_me/widgets/user/user.dart';
import 'package:repository_core/repository_core.dart';
import 'package:repository_http/repository_http.dart';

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
            await showDialog<int>(
                context: ctx,
                builder: (BuildContext context) => UserForm(
                  errors: const {},
                  repeatPassword: false,
                  titleL10nKey: 'User.login.title',
                  submitL10nKey: 'User.login.submit',
                  onSubmit:  (Map<String, String> credentials) {
                    // todo: legacyBloc.add(AccountAttached)
                    // todo: accountsBloc.add(EntitiesLoaded)
                  },
                ));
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
