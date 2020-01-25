import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/bloc/replication_bloc.dart';
import 'package:remem_me/l10n.dart';

class LoginDialog extends StatefulWidget {
  LoginDialog(this.bloc);

  final ReplicationBloc bloc;

  @override
  State<StatefulWidget> createState() {
    return _LoginDialogState(bloc);
  }
}

/// Dialog for editing the name of a tag
class _LoginDialogState extends State<LoginDialog> {
  _LoginDialogState(this.bloc);

  final ReplicationBloc bloc;
  final _formKey = GlobalKey<FormState>();
  final _fieldKeyEmail = GlobalKey<FormFieldState>();
  final _fieldKeyPassword = GlobalKey<FormFieldState>();
  final _credentials = <String, String>{};

  @override
  Widget build(BuildContext ctx) {
    return StreamBuilder(
        stream: bloc.state$,
        builder: (context, AsyncSnapshot<ReplicationState> snapshot) =>
            AlertDialog(
              content: Form(
                  key: _formKey,
                  child: Column(children: [
                    TextFormField(
                      key: _fieldKeyEmail,
                      decoration: const InputDecoration(
                        labelText: 'Email', // todo: i18n
                      ),
                      onSaved: (String value) {
                        setState(() {
                          _credentials['username'] = value;
                        });
                      },
                      validator: (String value) {
                        if (value.isEmpty) {
                          return L10ns.of(ctx)
                              .translate('validatorNotEmpty'); // todo: i18n
                        }
                        return null;
                      },
                    ),
                    TextFormField(
                      key: _fieldKeyPassword,
                      decoration: const InputDecoration(
                        labelText: 'Password', // todo: i18n
                      ),
                      onSaved: (String value) {
                        setState(() {
                          _credentials['password'] = value;
                        });
                      },
                      validator: (String value) {
                        if (value.isEmpty) {
                          return L10ns.of(ctx)
                              .translate('validatorNotEmpty'); // todo: i18n
                        }
                        return null;
                      },
                    )
                  ])),
              actions: !snapshot.hasData
                  ? <Widget>[]
                  : <Widget>[
                      FlatButton(
                        child: Text(L10ns.of(ctx).translate('action_sync')),
                        onPressed: snapshot.data != ReplicationState.LOGGED_OUT ? () async {
                          await bloc.replicate();
                          Navigator.of(ctx).pop();
                        } : null,  // null -> button disabled
                      ),
                      snapshot.data == ReplicationState.LOGGED_OUT
                          ? FlatButton(
                              child:
                                  Text(L10ns.of(ctx).translate('action_login')),
                              onPressed: () async {
                                if (_formKey.currentState.validate()) {
                                  _formKey.currentState.save();
                                  await bloc.login(_credentials);
                                  Navigator.of(ctx).pop();
                                }
                              },
                            )
                          : FlatButton(
                              child: Text(
                                  L10ns.of(ctx).translate('action_logout')),
                              onPressed: () async {
                                await bloc.logout();
                                Navigator.of(ctx).pop();
                              },
                            ),
                    ],
            ));
  }
}
