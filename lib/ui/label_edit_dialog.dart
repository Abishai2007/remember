import 'package:flutter/material.dart';
import 'package:remem_me/model/label.dart';
import 'package:remem_me/repository/label_repository.dart';

import '../l10n.dart';

class LabelEditDialog extends StatefulWidget {
  LabelEditDialog(this.label);
  final Label label;

  @override
  State<StatefulWidget> createState() {
    return _LabelEditDialogState(label);
  }

}

/// Dialog for editing the name of a label
class _LabelEditDialogState extends State<LabelEditDialog> {
  _LabelEditDialogState(this.label);
  final Label label;
  final fieldKey = GlobalKey<FormFieldState>();

  @override
  Widget build(BuildContext ctx) {
    return AlertDialog(
      content: TextFormField(
        key: fieldKey,
        initialValue: label.text,
        decoration: const InputDecoration(
          icon: Icon(Icons.label),
          labelText: 'Label',  // todo: i18n
        ),
        onSaved: (String value) {
          setState(() {
            label.text = value;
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
            if(fieldKey.currentState.validate()) {
              fieldKey.currentState.save();
              int labelId;
              if (label.id == null) {
                labelId = await LabelRepository.instance.insert(label);
              } else {
                labelId = await LabelRepository.instance.update(label);
              }
              Navigator.of(ctx).pop(labelId);
            }
          },
        ),
      ],
    );
  }
}
