import 'package:flutter/material.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/widgets/form/form.dart';
import 'package:remem_me/widgets/form/validator.dart';

typedef OnLoginCallback = Function(Map<String, String> credentials);

class UserForm extends StatefulWidget {
  final Map<String, String?>? initial;
  final OnLoginCallback? onSubmit;
  final String? titleL10nKey;
  final String? submitL10nKey;
  final bool repeatPassword;
  final bool emailAsUsername;
  final Map<String, List<String?>>? errors;

  const UserForm({Key? key,
    this.initial,
    this.onSubmit,
    this.repeatPassword = false,
    this.emailAsUsername = true,
    this.titleL10nKey,
    this.submitL10nKey,
    this.errors = const {}})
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
      Text(L10n.of(ctx)!.t8(widget.titleL10nKey!)!,
          style: Theme
              .of(ctx)
              .textTheme
              .headline6),
    ];

    if (widget.errors!['messages'] != null) {
      fields.addAll([
        SizedBox(height: _spacing),
        Text(widget.errors!['messages']!.join('\n'),
            style: Theme
                .of(ctx)
                .textTheme
                .bodyText1!
                .copyWith(color: Theme
                .of(ctx)
                .errorColor))
      ]);
    }

    fields.addAll([
      SizedBox(height: _spacing),
      widget.emailAsUsername ? _emailField(ctx) : _nameField(ctx),
      SizedBox(height: _spacing),
      StringInput(
          fieldKey: _fieldKeyPassword,
          l10nKey: 'User.password',
          iconData: Icons.security_rounded,
          initialValue: widget.initial!['password'],
          autofillHints: [AutofillHints.password],
          obscureText: true,
          validator: Validators.compose([
            Validators.error<String?>(
                widget.errors!['password'], widget.initial!['password']),
            Validators.minLength(ctx, 4),
          ]),
          autovalidateMode: widget.initial!['password'] != null
              ? AutovalidateMode.always
              : AutovalidateMode.disabled,
          onSaved: (value) => _credentials['password'] = value!.trim()),
    ]);

    if (widget.repeatPassword) {
      fields.addAll([
        SizedBox(height: _spacing),
        StringInput(
            l10nKey: 'User.passwordRepeat',
            iconData: Icons.replay_rounded,
            obscureText: true,
            validator: Validators.equal(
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
              if (_formKey.currentState!.validate()) {
                _formKey.currentState!.save();
                widget.onSubmit!(_credentials);
              }
            },
            child: Text(L10n.of(ctx)!.t8(widget.submitL10nKey!)!.toUpperCase()),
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


  StringInput _emailField(BuildContext ctx) {
    return StringInput(
        l10nKey: 'User.email',
        iconData: Icons.email_rounded,
        initialValue: widget.initial!['email'],
        autofillHints: [AutofillHints.email],
        validator: Validators.compose([
          Validators.error<String?>(widget.errors!['email'], widget.initial!['email']),
          Validators.email(ctx)
        ]),
        autovalidateMode: widget.initial!['email'] != null
            ? AutovalidateMode.always
            : AutovalidateMode.disabled,
        onSaved: (value) => _credentials['email'] = value!.trim());
  }

  StringInput _nameField(BuildContext ctx) {
    return StringInput(
        l10nKey: 'User.name',
        iconData: Icons.folder_shared_rounded,
        initialValue: widget.initial!['name'],
        autofillHints: [AutofillHints.username],
        validator:
        Validators.error<String?>(
            widget.errors!['name'], widget.initial!['name']),
        autovalidateMode: widget.initial!['name'] != null
            ? AutovalidateMode.always
            : AutovalidateMode.disabled,
        onSaved: (value) => _credentials['name'] = value!.trim());
  }

}
