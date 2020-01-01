import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:moor/moor.dart' as db;
import 'package:provider/provider.dart';
import 'package:remem_me/bloc/preference_bloc.dart';
import 'package:remem_me/database/database.dart';
import 'package:remem_me/util/const.dart';

import '../l10n.dart';

class LoginDialog extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _LoginDialogState();
  }
}

/// Dialog for editing the name of a tag
class _LoginDialogState extends State<LoginDialog> {
  final _formKey = GlobalKey<FormState>();
  final _fieldKeyEmail = GlobalKey<FormFieldState>();
  final _fieldKeyPassword = GlobalKey<FormFieldState>();
  final _credentials = <String, String>{};

  @override
  Widget build(BuildContext ctx) {
    return AlertDialog(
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
      actions: <Widget>[
        FlatButton(
          child: Text(L10ns.of(ctx).translate('action_save')),
          onPressed: () async {
            if (_formKey.currentState.validate()) {
              _formKey.currentState.save();
              _login(ctx);
              Navigator.of(ctx).pop();
            }
          },
        ),
      ],
    );
  }

  Future<void> _login(BuildContext ctx) async {
    final response = await http.post('http://192.168.1.106:8080/login',
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(_credentials));
    final data = json.decode(response.body);
    ['username', 'access_token', 'refresh_token', 'token_type'].forEach((key) =>
        _setPreference(ctx, key, data));
  }

  Future<int> _setPreference(BuildContext ctx, String key, dynamic data) {
    PreferenceBloc prefs = Provider.of<PreferenceBloc>(ctx, listen: false);
    return prefs.set(PreferencesCompanion(
        key: db.Value(key),
        value: db.Value(data[key]),
        type: db.Value(PREF_HIDDEN)));
  }


}
