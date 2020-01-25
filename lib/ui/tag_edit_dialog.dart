import 'package:flutter/material.dart';
import 'package:moor/moor.dart';
import 'package:remem_me/database/database.dart';
import 'package:remem_me/l10n.dart';
import 'package:remem_me/repository/tag_repository.dart';

class TagEditDialog extends StatefulWidget {
  TagEditDialog({this.tag});
  final TagsCompanion tag;

  @override
  State<StatefulWidget> createState() {
    return _TagEditDialogState(tag);
  }

}

/// Dialog for editing the name of a tag
class _TagEditDialogState extends State<TagEditDialog> {
  _TagEditDialogState(this.tag);
  TagsCompanion tag;
  final fieldKey = GlobalKey<FormFieldState>();

  @override
  Widget build(BuildContext ctx) {
    return AlertDialog(
      content: TextFormField(
        key: fieldKey,
        initialValue: tag.name.value ?? '',
        decoration: const InputDecoration(
          icon: Icon(Icons.label),
          labelText: 'Tag',  // todo: i18n
        ),
        onSaved: (String value) {
          setState(() {
            tag = tag.copyWith(name: Value(value));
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
              String tagId;
              if (!tag.id.present) {
                tagId = await TagRepository.instance.insert(tag);
              } else {
                tagId = tag.id.value;
                await TagRepository.instance.update(tag);
              }
              Navigator.of(ctx).pop(tagId);
            }
          },
        ),
      ],
    );
  }
}
