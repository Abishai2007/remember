import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:remem_me/bloc/account_bloc.dart';
import 'package:remem_me/bloc/preference_bloc.dart';
import 'package:remem_me/database/database.dart';
import 'package:remem_me/l10n.dart';
import 'package:remem_me/ui/empty.dart';
import 'package:remem_me/util/theme.dart';

import '../loading.dart';

class AccountPage extends StatelessWidget {
  AccountBloc _bloc(BuildContext ctx) {
    return Provider.of<AccountBloc>(ctx);
  }


  @override
  Widget build(BuildContext ctx) {
    return Scaffold(
        appBar: AppBar(
          title: Text(L10ns.of(ctx).translate('menu.settings')),
          backgroundColor: RememMeTheme.appColor,
        ),
        body: Container(
            margin: EdgeInsets.all(16.0),
            child: _content(ctx))
    );
  }

  Widget _content(BuildContext ctx) {
    return StreamBuilder<ReplicationState>(
      stream: _bloc(ctx).replicationState$,
      builder: (ctx, snapshot) {
        return Text('Account Page');
      },
    );
  }

}


