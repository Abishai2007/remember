import 'package:flutter/material.dart';
import 'package:remem_me/model/tag.dart';
import 'package:remem_me/repository/tag_repository.dart';

import '../l10n.dart';

class TagEditDialog extends StatefulWidget {
  TagEditDialog(this.tag);
  final Tag tag;

  @override
  State<StatefulWidget> createState() {
    return _TagEditDialogState(tag);
  }

}

/// Dialog for editing the name of a tag
class _TagEditDialogState extends State<TagEditDialog> {
  _TagEditDialogState(this.tag);
  final Tag tag;
  final fieldKey = GlobalKey<FormFieldState>();

  @override
  Widget build(BuildContext ctx) {
    return AlertDialog(
      content: TextFormField(
        key: fieldKey,
        initialValue: tag.text,
        decoration: const InputDecoration(
          icon: Icon(Icons.label),
          labelText: 'Tag',  // todo: i18n
        ),
        onSaved: (String value) {
          setState(() {
            tag.text = value;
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
              int tagId;
              if (tag.id == null) {
                tagId = await TagRepository.instance.insert(tag);
              } else {
                tagId = await TagRepository.instance.update(tag);
              }
              Navigator.of(ctx).pop(tagId);
            }
          },
        ),
      ],
    );
  }
}
