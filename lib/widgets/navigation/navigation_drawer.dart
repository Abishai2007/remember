import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:message_core/message_core.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/entities/entities.dart';
import 'package:remem_me/blocs/navigation/navigation.dart';
import 'package:remem_me/services/replication_service.dart';
import 'package:repository/repository.dart';

import '../../theme.dart';
import 'navigation.dart';

class NavigationDrawer extends StatefulWidget implements Navigation {
  final bool poppable;
  final NavigationCubit nav;

  const NavigationDrawer({Key? key, this.poppable = true, required this.nav})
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
        poppable: widget.poppable,
      ));
    } else {
      items.add(NavigationMenu(
        poppable: widget.poppable,
        nav: widget.nav,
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
              accountName: Row(children: [
                Expanded(
                    child: Text(state is AccountsLoadSuccess &&
                            state.currentAccount != null
                        ? state.currentAccount!.name
                        : L10n.of(ctx)!.t8('Account.none'))),
                if (!kIsWeb)
                  Material(
                      color: Colors.transparent,
                      child: InkWell(
                          splashColor: AppTheme.appBar.splashColor,
                          highlightColor: Colors.transparent,
                          onTap: () {
                            ReplicationService().replicate();
                            if (widget.poppable) Navigator.pop(ctx);
                          },
                          onLongPress: () {
                            ReplicationService().replicate(all: true);
                            if (widget.poppable) Navigator.pop(ctx);
                          },
                          child: Icon(Icons.refresh_rounded,
                              color: AppTheme.appBar.iconTheme.color))),
              ]),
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
}
