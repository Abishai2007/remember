import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../l10n.dart';

class LoginDialog extends StatefulWidget {

  @override
  State<StatefulWidget> createState() {
    return _LoginDialogState();
  }

}

/// Dialog for editing the name of a tag
class _LoginDialogState extends State<LoginDialog> {
  final fieldKeyUsername = GlobalKey<FormFieldState>();
  final fieldKeyPassword = GlobalKey<FormFieldState>();

  @override
  Widget build(BuildContext ctx) {
    return AlertDialog(
      content:   /*  return Form(
      key: _formKey,
      ... */
      TextFormField(
        key: fieldKeyUsername,
        decoration: const InputDecoration(
          icon: Icon(Icons.label),
          labelText: 'Tag',  // todo: i18n
        ),
        onSaved: (String value) {
          setState(() {
            // tag.text = value;
          });
        },
        validator: (String value) {
          if (value.isEmpty) {
            return L10ns.of(ctx).translate('validatorNotEmpty'); // todo: i18n
          }
          return null;
        },
      ),
      actions: <Widget>[
        FlatButton(
          child: Text(L10ns.of(ctx).translate('action_save')),
          onPressed: () async {
            if(fieldKeyUsername.currentState.validate()) {
              fieldKeyUsername.currentState.save();
              int tagId;
              /*if (tag.id == null) {
                tagId = await TagRepository.instance.insert(tag);
              } else {
                tagId = await TagRepository.instance.update(tag);
              }*/
              Navigator.of(ctx).pop(tagId);
            }
          },
        ),
      ],
    );
  }
}
