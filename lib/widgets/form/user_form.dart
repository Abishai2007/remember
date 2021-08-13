import 'package:flutter/material.dart';
import 'package:message_core/message_core.dart';

typedef OnSubmitCallback = Function(Map<String, String> credentials);

abstract class UserForm extends StatefulWidget {
  final OnSubmitCallback onSubmit;
  final String submitLabel;
  final bool hasRepeatPassword = false;

  const UserForm({Key? key, required this.onSubmit, required this.submitLabel})
      : super(key: key);
}

/// Dialog for credentials
abstract class UserFormState<T extends UserForm> extends State<T> {
  final spacing = 16.0;
  final formKey = GlobalKey<FormState>();
  final fieldKeyUser = GlobalKey<FormFieldState>();
  final fieldKeyPassword = GlobalKey<FormFieldState>();
  final credentials = <String, String>{};
  Map<String, List<String>> errors = {};

  List<Widget> errorMessages(BuildContext ctx) {
    return errors['messages'] != null
        ? [
            Text(errors['messages']!.join('\n'),
                style: Theme.of(ctx)
                    .textTheme
                    .bodyText1!
                    .copyWith(color: Theme.of(ctx).errorColor)),
            SizedBox(height: spacing),
          ]
        : [];
  }


  Widget form() {
    return Form(
        key: formKey,
        child: AutofillGroup(
            child: Column(mainAxisSize: MainAxisSize.min, children: fields())));
  }


  Widget submitButton() {
    return ElevatedButton(
      child: Text(L10n.of(context)!.t8(widget.submitLabel)!),
      onPressed: () async {
        if (formKey.currentState!.validate()) {
          formKey.currentState!.save();
          widget.onSubmit(credentials);
        }
      },
    );
  }

  List<Widget> fields() {
    return errorMessages(context);
  }

  Widget fieldUser() => TextFormField(
        key: fieldKeyUser,
        autofillHints: [AutofillHints.email, AutofillHints.username],
        decoration: const InputDecoration(
          labelText: 'Email', // todo: i18n
        ),
        onSaved: (String? value) {
          setState(() {
            credentials['username'] = value!.trim();
          });
        },
        validator: (String? value) {
          if (value!.isEmpty) {
            return L10n.of(context)!.t8('validatorNotEmpty'); // todo: i18n
          }
          return null;
        },
      );

  Widget fieldPassword() => TextFormField(
        key: fieldKeyPassword,
        autofillHints: [AutofillHints.password],
        obscureText: true,
        decoration: const InputDecoration(
          labelText: 'Password', // todo: i18n
        ),
        onSaved: (String? value) {
          setState(() {
            credentials['password'] = value!.trim();
          });
        },
        validator: (String? value) {
          if (value!.isEmpty) {
            return L10n.of(context)!.t8('validatorNotEmpty'); // todo: i18n
          }
          return null;
        },
      );
}
