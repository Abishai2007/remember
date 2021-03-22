import 'package:flutter/material.dart';
import 'package:remem_me/l10n.dart';
import 'package:remem_me/widgets/form/form.dart';

typedef OnLoginCallback = Function(Map<String, String> credentials);

class UserForm extends StatefulWidget {
  const UserForm({Key key, this.onAction}) : super(key: key);

  final OnLoginCallback onAction;
  final String actionLabel = 'auth_login';
  final bool hasRepeatPassword = false;

  @override
  State<StatefulWidget> createState() {
    return _UserFormState();
  }
}

class ImportForm extends UserForm {
  final String actionLabel = 'action.import';

  @override
  State<StatefulWidget> createState() {
    return _UserFormState();
  }
}

/// Dialog for credentials
class _UserFormState extends State<UserForm> {
  static final _formKey = GlobalKey<FormState>();
  final _credentials = <String, String>{};

  static final _spacing = 16.0;

  @override
  Widget build(BuildContext ctx) {
    // final fields = [fieldUser(ctx), fieldPassword(ctx)];

    final fields = [
      StringInput(
          l10nKey: 'User.email',
          iconData: Icons.email_rounded,
          autofillHints: [AutofillHints.email, AutofillHints.username],
          validator: (val) =>
              val.trim().isEmpty ? L10ns.of(ctx).t8('edit_error') : null,
          onSaved: (value) => _credentials['email'] = value.trim()),
      SizedBox(height: _spacing),
      StringInput(
          l10nKey: 'User.password',
          iconData: Icons.security_outlined,
          autofillHints: [AutofillHints.password],
          validator: (val) =>
              val.trim().isEmpty ? L10ns.of(ctx).t8('edit_error') : null,
          onSaved: (value) => _credentials['password'] = value.trim()),
      SizedBox(height: _spacing),
      ElevatedButton(
        onPressed: () {
          if (_formKey.currentState.validate()) {
            _formKey.currentState.save();
            widget.onAction(_credentials);
            Navigator.of(ctx).pop();
          }
        },
        child: Text(L10ns.of(ctx).t8(widget.actionLabel)),
      ),
    ];

    if (widget.hasRepeatPassword) {
      fields.add(fieldPassword(ctx)); // todo: validation
    }

    final actions = <Widget>[
      RaisedButton(
        child: Text(L10ns.of(ctx).t8(widget.actionLabel)),
        onPressed: () async {
          if (_formKey.currentState.validate()) {
            _formKey.currentState.save();
            widget.onAction(_credentials);
            Navigator.of(ctx).pop();
          }
        },
      )
    ];

    return Padding(
        padding: EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: AutofillGroup(
              child: Column(
                  mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: fields,
              ))));
  }

  Widget fieldUser(BuildContext ctx) => TextFormField(
        autofillHints: [AutofillHints.email, AutofillHints.username],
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
            return L10ns.of(ctx).t8('validatorNotEmpty'); // todo: i18n
          }
          return null;
        },
      );

  Widget fieldPassword(BuildContext ctx) => TextFormField(
        autofillHints: [AutofillHints.password],
        obscureText: true,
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
            return L10ns.of(ctx).t8('validatorNotEmpty'); // todo: i18n
          }
          return null;
        },
      );
}
