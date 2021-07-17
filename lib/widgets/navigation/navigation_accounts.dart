import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/entities/entities.dart';
import 'package:remem_me/services/legacy_service.dart';
import 'package:remem_me/widgets/navigation/navigation.dart';
import 'package:remem_me/widgets/user/user.dart';
import 'package:repository_core/repository_core.dart';

import '../../routes.dart';

class NavigationAccounts extends StatelessWidget {
  final Function onAction;

  const NavigationAccounts({Key key, this.onAction}) : super(key: key);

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
          onTap: () {
            Navigator.pop(ctx);
            onAction(HomeMenuAction.attachAccount);
          },
        ));
        tiles.add(ListTile(
          leading: Icon(Icons.add),
          title: Text(L10n.of(ctx).t8('Account.create')),
          onTap: () async {
            Navigator.pop(ctx);
            onAction(HomeMenuAction.addAccount);
          },
        ));
        tiles.add(ListTile(
          leading: Icon(Icons.restore_from_trash_rounded),
          title: Text(L10n.of(ctx).t8('Account.restore')),
          onTap: () async {
            Navigator.pop(ctx);
            onAction(HomeMenuAction.accountBin);
          },
        ));
        return Column(children: tiles);
      } else {
        return SizedBox.shrink();
      }
    });
  }
}
