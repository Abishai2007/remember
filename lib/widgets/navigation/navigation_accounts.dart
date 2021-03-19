import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/entities/entities.dart';
import 'package:remem_me/models/models.dart';
import 'package:repository_core/repository_core.dart';

import '../../l10n.dart';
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
          leading: Icon(Icons.add),
          title: Text(L10ns.of(ctx).t8('menu_account')),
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
