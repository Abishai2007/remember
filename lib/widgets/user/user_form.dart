import 'package:flutter/material.dart';
import 'package:message_core/src/l10n.dart';
import 'package:remem_me/widgets/form/form.dart';
import 'package:remem_me/widgets/form/validator.dart';

typedef OnLoginCallback = Function(Map<String, String> credentials);

class UserForm extends StatefulWidget {
  final OnLoginCallback onSubmit;
  final String titleL10nKey;
  final String submitL10nKey;
  final bool repeatPassword;
  final String errorMessage;

  const UserForm(
      {Key key,
      this.onSubmit,
      this.repeatPassword = false,
      this.titleL10nKey,
      this.submitL10nKey,
      this.errorMessage})
      : super(key: key);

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

/// Form for credentials
class _UserFormState extends State<UserForm> {
  final _formKey = GlobalKey<FormState>();
  final _fieldKeyPassword = GlobalKey<FormFieldState>();
  final _credentials = <String, String>{};

  static final _spacing = 16.0;

  @override
  Widget build(BuildContext ctx) {
    // final fields = [fieldUser(ctx), fieldPassword(ctx)];

    final fields = <Widget>[
      Text(L10n.of(ctx).t8(widget.titleL10nKey),
          style: Theme.of(ctx).textTheme.headline6),
      ];


    if (widget.errorMessage != null) {
      fields.addAll([
        SizedBox(height: _spacing),
        Text(
            widget.errorMessage,
            style: Theme.of(ctx)
                .textTheme
                .bodyText1
                .copyWith(color: Theme.of(ctx).errorColor))
      ]);
    }

    fields.addAll([
      SizedBox(height: _spacing),
      StringInput(
          l10nKey: 'User.email',
          iconData: Icons.email_rounded,
          autofillHints: [AutofillHints.email, AutofillHints.username],
          validator: Validator.email(ctx),
          onSaved: (value) => _credentials['email'] = value.trim()),
      SizedBox(height: _spacing),
      StringInput(
          fieldKey: _fieldKeyPassword,
          l10nKey: 'User.password',
          iconData: Icons.security_rounded,
          autofillHints: [AutofillHints.password],
          obscureText: true,
          validator: Validator.minLength(ctx, 4),
          onSaved: (value) => _credentials['password'] = value.trim()),
    ]);

    if (widget.repeatPassword) {
      fields.addAll([
        SizedBox(height: _spacing),
        StringInput(
            l10nKey: 'User.passwordRepeat',
            iconData: Icons.replay_rounded,
            obscureText: true,
            validator: Validator.equal(
              ctx,
              _fieldKeyPassword,
              'User.password',
            ),
            onSaved: (_) {}),
      ]); // todo: validation
    }

    fields.addAll([
      SizedBox(height: _spacing),
      Container(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () {
              if (_formKey.currentState.validate()) {
                _formKey.currentState.save();
                widget.onSubmit(_credentials);
              }
            },
            child: Text(L10n.of(ctx).t8(widget.submitL10nKey).toUpperCase()),
          )),
    ]);

    return Dialog(
        child: Padding(
      padding: EdgeInsets.all(16),
      child: SingleChildScrollView(
          child: Form(
              key: _formKey,
              child: AutofillGroup(
                  child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: fields,
              )))),
    ));
  }
}

/*showDialog<void>(
    context: context,
    barrierDismissible: false, // user must tap button!
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text('AlertDialog Title'),
        content: SingleChildScrollView(
          child: ListBody(
            children: <Widget>[
              Text('This is a demo alert dialog.'),
              Text('Would you like to approve of this message?'),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(
            child: Text('Approve'),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
        ],
      );
    },
  );*/
