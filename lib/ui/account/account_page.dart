import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:remem_me/bloc/account_bloc.dart';
import 'package:remem_me/bloc/preference_bloc.dart';
import 'package:remem_me/l10n.dart';
import 'package:remem_me/ui/account/login_dialog.dart';
import 'package:remem_me/util/theme.dart';

class AccountPage extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    final prefs = Provider.of<PreferenceBloc>(ctx);
    return StreamBuilder<String>(
        stream: prefs.getString$('username'),
        builder: (ctx, snapshot) => Scaffold(
            appBar: AppBar(
              title: Text(snapshot.hasData ? snapshot.data : '',
                  style: TextStyle(fontWeight: FontWeight.w300)),
              backgroundColor: RememMeTheme.appColor,
            ),
            body:
                Container(margin: EdgeInsets.all(16.0), child: _content(ctx))));
  }

  Widget _content(BuildContext ctx) {
    final bloc = Provider.of<AccountBloc>(ctx);
    return StreamBuilder<ReplicationState>(
      stream: bloc.replicationState$,
      builder: (ctx, snapshot) {
        return ListView(
          padding: const EdgeInsets.all(8.0),
          children: <Widget>[
/*            ListTile(
              leading: Icon(Icons.account_circle),
              title: Text(prefs.getString('username'), style: TextStyle(fontWeight: FontWeight.w500),),
              onTap: () {},
            ),*/
            ListTile(
              leading: Icon(Icons.exit_to_app),
              title: Text(L10ns.of(ctx).translate('account.logout')),
              onTap: () {
                bloc.logout();
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              leading: Icon(Icons.sync),
              title: Text(L10ns.of(ctx).translate(snapshot.data != ReplicationState.SYNCHRONIZING ? 'account.syncNow' : 'account.synchronizing')),
              onTap: bloc.replicate,
              enabled: snapshot.data != ReplicationState.SYNCHRONIZING,
            ),
            ListTile(
                leading: Icon(Icons.cloud_download),
                title: Text(L10ns.of(ctx).translate('account.importLegacy')),
                subtitle:
                    Text(L10ns.of(ctx).translate('account.importLegacy.hint')),
                onTap: () async {
                  await showDialog<int>(
                      context: ctx, builder: (_) => ImportDialog(bloc));
                } // todo: initiate import, display success message
                ),
            ListTile(
                leading: Icon(Icons.security),
                title: Text(L10ns.of(ctx).translate('account.changePassword')),
                onTap: () {} // todo: send email,
                ),
            ListTile(
                leading: Icon(Icons.alternate_email),
                title: Text(L10ns.of(ctx).translate('account.changeEmail')),
                onTap: () {} // todo: send email,
                ),
            ListTile(
              leading: Icon(Icons.delete_forever),
              title: Text(L10ns.of(ctx).translate('account.delete')),
              subtitle: Text(L10ns.of(ctx).translate('account.delete.hint')),
            ),
          ],
        );
      },
    );
  }
}
