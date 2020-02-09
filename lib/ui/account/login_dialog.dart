import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/bloc/account_bloc.dart';
import 'package:remem_me/l10n.dart';

class LoginDialog extends StatefulWidget {
  LoginDialog(this.bloc);

  final AccountBloc bloc;

  @override
  State<StatefulWidget> createState() {
    return _LoginDialogState(action: bloc.login, actionLabel: 'action_login');
  }
}

class ImportDialog extends LoginDialog {
  ImportDialog(AccountBloc bloc) : super(bloc);

  @override
  State<StatefulWidget> createState() {
    return _LoginDialogState(action: bloc.import, actionLabel: 'action_import');
  }
}

/// Dialog for credentials
class _LoginDialogState extends State<LoginDialog> {
  _LoginDialogState(
      {this.action,
      this.actionLabel,
      this.hasRepeatPassword = false});

  final Future<void> Function(Map<String, String>) action;
  final String actionLabel;
  final bool hasRepeatPassword;
  final _formKey = GlobalKey<FormState>();
  final _fieldKeyUser = GlobalKey<FormFieldState>();
  final _fieldKeyPassword = GlobalKey<FormFieldState>();
  final _credentials = <String, String>{};

  @override
  Widget build(BuildContext ctx) {
    final fields = [fieldUser(ctx), fieldPassword(ctx)];
    if (this.hasRepeatPassword) {
      fields.add(fieldPassword(ctx)); // todo: validation
    }
    return AlertDialog(
      content: Form(
          key: _formKey,
          child: Column(mainAxisSize: MainAxisSize.min, children: fields)),
      actions: <Widget>[
        RaisedButton(
          child: Text(L10ns.of(ctx).translate(actionLabel)),
          onPressed: () async {
            if (_formKey.currentState.validate()) {
              _formKey.currentState.save();
              await action(_credentials);
              Navigator.of(ctx).pop();
            }
          },
        )
      ],
    );
  }

  Widget fieldUser(BuildContext ctx) => TextFormField(
        key: _fieldKeyUser,
        decoration: const InputDecoration(
          labelText: 'Email', // todo: i18n
        ),
        onSaved: (String value) {
          setState(() {
            _credentials['username'] = value.trim();
          });
        },
        validator: (String value) {
          if (value.isEmpty) {
            return L10ns.of(ctx).translate('validatorNotEmpty'); // todo: i18n
          }
          return null;
        },
      );

  Widget fieldPassword(BuildContext ctx) => TextFormField(
        key: _fieldKeyPassword,
        decoration: const InputDecoration(
          labelText: 'Password', // todo: i18n
        ),
        onSaved: (String value) {
          setState(() {
            _credentials['password'] = value.trim();
          });
        },
        validator: (String value) {
          if (value.isEmpty) {
            return L10ns.of(ctx).translate('validatorNotEmpty'); // todo: i18n
          }
          return null;
        },
      );
}
