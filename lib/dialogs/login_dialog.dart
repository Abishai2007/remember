import 'package:flutter/material.dart';
import 'package:message_core/message_core.dart';

typedef OnLoginCallback = Function(Map<String, String> credentials);

class LoginDialog extends StatefulWidget {
  const LoginDialog({Key? key, this.onAction}) : super(key: key);

  final OnLoginCallback? onAction;
  final String actionLabel = 'auth_login';
  final bool hasRepeatPassword = false;

  @override
  State<StatefulWidget> createState() {
    return _LoginDialogState();
  }
}

class ImportDialog extends LoginDialog {
  final String actionLabel = 'action.import';

  @override
  State<StatefulWidget> createState() {
    return _LoginDialogState();
  }
}

/// Dialog for credentials
class _LoginDialogState extends State<LoginDialog> {
  static final _formKey = GlobalKey<FormState>();
  static final _fieldKeyUser = GlobalKey<FormFieldState>();
  static final _fieldKeyPassword = GlobalKey<FormFieldState>();
  final _credentials = <String, String>{};

  @override
  Widget build(BuildContext ctx) {
    final fields = [fieldUser(ctx), fieldPassword(ctx)];
    if (widget.hasRepeatPassword) {
      fields.add(fieldPassword(ctx)); // todo: validation
    }
    return AlertDialog(
      content: Form(
          key: _formKey,
          child: AutofillGroup(child: Column(mainAxisSize: MainAxisSize.min, children: fields))),
      actions: <Widget>[
        RaisedButton(
          child: Text(L10n.of(ctx)!.t8(widget.actionLabel)!),
          onPressed: () async {
            if (_formKey.currentState!.validate()) {
              _formKey.currentState!.save();
              widget.onAction!(_credentials);
              Navigator.of(ctx).pop();
            }
          },
        )
      ],
    );
  }

  Widget fieldUser(BuildContext ctx) => TextFormField(
        key: _fieldKeyUser,
        autofillHints: [AutofillHints.email, AutofillHints.username],
        decoration: const InputDecoration(
          labelText: 'Email', // todo: i18n
        ),
        onSaved: (String? value) {
          setState(() {
            _credentials['username'] = value!.trim();
          });
        },
        validator: (String? value) {
          if (value!.isEmpty) {
            return L10n.of(ctx)!.t8('validatorNotEmpty'); // todo: i18n
          }
          return null;
        },
      );

  Widget fieldPassword(BuildContext ctx) => TextFormField(
        key: _fieldKeyPassword,
        autofillHints: [AutofillHints.password],
        obscureText: true,
        decoration: const InputDecoration(
          labelText: 'Password', // todo: i18n
        ),
        onSaved: (String? value) {
          setState(() {
            _credentials['password'] = value!.trim();
          });
        },
        validator: (String? value) {
          if (value!.isEmpty) {
            return L10n.of(ctx)!.t8('validatorNotEmpty'); // todo: i18n
          }
          return null;
        },
      );
}
