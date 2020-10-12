import 'package:flutter/material.dart';
import 'package:remem_me/l10n.dart';
import 'package:repository_core/repository_core.dart';


typedef OnSaveCallback<T extends Entity> = Function(T item);


class TagEditDialog extends StatefulWidget {
  TagEditDialog({this.tag, this.onSave});
  final Tag tag;
  final OnSaveCallback<Tag> onSave;

  @override
  State<StatefulWidget> createState() {
    return _TagEditDialogState(tag);
  }

}

/// Dialog for editing the name of a tag
class _TagEditDialogState extends State<TagEditDialog> {
  _TagEditDialogState(this._tag);
  Tag _tag;
  final _fieldKey = GlobalKey<FormFieldState>();

  @override
  Widget build(BuildContext ctx) {
    return AlertDialog(
      content: TextFormField(
        key: _fieldKey,
        initialValue: _tag.text ?? '',
        decoration: const InputDecoration(
          icon: Icon(Icons.label),
          labelText: 'Tag',  // todo: i18n
        ),
        onSaved: (String value) {
          setState(() {
            _tag = _tag.copyWith(text: value);
          });
        },
        validator: (String value) {
          if (value.isEmpty) {
            return L10ns.of(ctx).t8('edit_invalid'); // todo: i18n
          }
          return null;
        },
      ),
      actions: <Widget>[
        FlatButton(
          child: Text(L10ns.of(ctx).t8('ok')),
          onPressed: () async {
            if(_fieldKey.currentState.validate()) {
              _fieldKey.currentState.save();
              widget.onSave(_tag);
              Navigator.of(ctx).pop();
            }
          },
        ),
      ],
    );
  }
}
