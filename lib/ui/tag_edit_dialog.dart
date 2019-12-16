import 'package:flutter/material.dart';
import 'package:moor_flutter/moor_flutter.dart';
import 'package:remem_me/database/database.dart';
import 'package:remem_me/repository/tag_repository.dart';

import '../l10n.dart';

class TagEditDialog extends StatefulWidget {
  TagEditDialog({this.tag, this.deckId});
  final Tag tag;
  final int deckId;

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
  String name;

  @override
  Widget build(BuildContext ctx) {
    name = tag.name;
    return AlertDialog(
      content: TextFormField(
        key: fieldKey,
        initialValue: tag.name,
        decoration: const InputDecoration(
          icon: Icon(Icons.label),
          labelText: 'Tag',  // todo: i18n
        ),
        onSaved: (String value) {
          setState(() {
            name = value;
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
              final companion = TagsCompanion(name: Value(name));
              if (tag.id == null) {
                tagId = await TagRepository.instance.insert(companion);
              } else {
                tagId = tag.id;
                await TagRepository.instance.update(companion);
              }
              Navigator.of(ctx).pop(tagId);
            }
          },
        ),
      ],
    );
  }
}
