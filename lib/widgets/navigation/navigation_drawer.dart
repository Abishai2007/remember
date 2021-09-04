import 'package:beamer/beamer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:message_core/message_core.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:remem_me/beamer/beamer.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/entities/entities.dart';
import 'package:remem_me/services/legacy_service.dart';
import 'package:remem_me/utils/build_context.dart';
import 'package:remem_me/widgets/user/user.dart';
import 'package:repository_core/repository_core.dart';
import 'package:repository_http/repository_http.dart';

import 'navigation.dart';

enum HomeMenuAction {
  attachAccount,
  addAccount,
  editAccount,
  accountBin,
  login,
  logout,
}

class NavigationDrawer extends StatefulWidget {
  final bool popping;
  final GlobalKey<BeamerState> beamer;


  const NavigationDrawer({Key? key, required this.beamer, this.popping = true})
      : super(key: key);

  @override
  State<StatefulWidget> createState() => _NavigationDrawerState();
}

class _NavigationDrawerState extends State<NavigationDrawer> {
  bool isInAccountMode = false;

  @override
  Widget build(BuildContext ctx) {
    final items = <Widget>[];
    items.add(_header(ctx));
    if (isInAccountMode) {
      items.add(NavigationAccounts(
        onAction: _do,
        popping: widget.popping,
      ));
    } else {
      items.add(NavigationMenu(
        beamer: widget.beamer,
        onAction: _do,
        popping: widget.popping,
      ));
    }
    return Drawer(
      elevation: 0,
      // Add a ListView to the drawer. This ensures the user can scroll
      // through the options in the drawer if there isn't enough vertical
      // space to fit everything.
      child: Column(children: [
        Expanded(
            child: ListView(
                // Important: Remove any padding from the ListView.
                padding: EdgeInsets.zero,
                children: items)),
        FutureBuilder(
          future: PackageInfo.fromPlatform(),
          builder: (BuildContext context, AsyncSnapshot<PackageInfo> snapshot) {
            return Text('Version ' + (snapshot.data?.version ?? ''));
          },
        ),
      ]),
    );
  }

  Widget _header(BuildContext ctx) {
    return BlocBuilder<AccountsBloc, EntitiesState<AccountEntity>>(
        builder: (context, state) => UserAccountsDrawerHeader(
              accountName: Text(
                  state is AccountsLoadSuccess && state.currentAccount != null
                      ? state.currentAccount!.name
                      : L10n.of(ctx)!.t8('Account.none')!),
              accountEmail: null,
              onDetailsPressed: () =>
                  setState(() => isInAccountMode = !isInAccountMode),
              decoration: BoxDecoration(
                image: DecorationImage(
                    image: AssetImage('assets/img/bg_title.png'),
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter),
              ),
            ));
  }


  void _do(HomeMenuAction action, {dynamic payload}) {
    switch (action) {
      case HomeMenuAction.attachAccount:
        _attachAccount(context);
        break;
      case HomeMenuAction.login:
      // TODO: Handle this case.
        break;
      case HomeMenuAction.logout:
        BlocProvider.of<AuthBloc>(context).add(LoggedOut());
        context.beamToNamed(AuthLocation.start);
        break;
      case HomeMenuAction.addAccount:
        context.beamToNamed(AppLocation.accountAdd);
        break;
      case HomeMenuAction.editAccount:
        context.beamToNamed(AppLocation.accountEdit,
            data: {'account': currentAccount(context)});
        break;
      case HomeMenuAction.accountBin:
        context.beamToNamed(AppLocation.accountBin);
        break;
    }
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
