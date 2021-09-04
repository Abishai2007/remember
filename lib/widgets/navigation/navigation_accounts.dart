import 'package:beamer/beamer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/beamer/beamer.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/entities/entities.dart';
import 'package:remem_me/services/legacy_service.dart';
import 'package:remem_me/widgets/navigation/navigation.dart';
import 'package:remem_me/widgets/user/user.dart';
import 'package:repository_core/repository_core.dart';

class NavigationAccounts extends StatelessWidget implements Navigation {
  final bool poppable;
  final GlobalKey<BeamerState> beamer;

  const NavigationAccounts(
      {Key? key, required this.beamer, this.poppable = true})
      : super(key: key);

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
                    beamToNamed(AppLocation.box);
                    if (poppable) Navigator.pop(ctx);
                  },
                ))
            .toList();
        tiles.add(ListTile(
          leading: Icon(Icons.drive_folder_upload),
          title: Text(L10n.of(ctx)!.t8('Account.add')!),
          onTap: () {
            _attachAccount(ctx);
            },
        ));
        tiles.add(ListTile(
          leading: Icon(Icons.add),
          title: Text(L10n.of(ctx)!.t8('Account.create')!),
          onTap: () async {
            beamToNamed(AppLocation.accountAdd);
            if (poppable) Navigator.pop(ctx);
          },
        ));
        tiles.add(ListTile(
          leading: Icon(Icons.restore_from_trash_rounded),
          title: Text(L10n.of(ctx)!.t8('Account.restore')!),
          onTap: () async {
            beamToNamed(AppLocation.accountBin);
            if (poppable) Navigator.pop(ctx);
          },
        ));
        return Column(children: tiles);
      } else {
        return SizedBox.shrink();
      }
    });
  }

  get beamToNamed {
    return beamer.currentState!.routerDelegate.beamToNamed;
  }

  get popBeamLocation {
    return beamer.currentState!.routerDelegate.popBeamLocation;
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
                onCancel: () => Navigator.of(ctx).pop(),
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
                    Navigator.of(ctx).pop();
                  } on MessageException catch (e) {
                    Navigator.of(ctx).pop(e.messages);
                  }
                },
              ))));
    }
  }
}
