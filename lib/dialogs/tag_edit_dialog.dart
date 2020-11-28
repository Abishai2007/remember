import 'package:flutter/material.dart';
import 'package:remem_me/l10n.dart';
import 'package:repository_core/repository_core.dart';


typedef OnSaveCallback<T extends Entity> = Function(T item);


class TagEditDialog extends StatefulWidget {
  TagEditDialog({this.tag, this.onSave});
  final TagEntity tag;
  final OnSaveCallback<TagEntity> onSave;

  @override
  State<StatefulWidget> createState() {
    return _TagEditDialogState();
  }

}

/// Dialog for editing the name of a tag
class _TagEditDialogState extends State<TagEditDialog> {
  static final _fieldKey = GlobalKey<FormFieldState>();
  String _text;

  @override
  Widget build(BuildContext ctx) {
    return AlertDialog(
      content: TextFormField(
        key: _fieldKey,
        initialValue: widget.tag?.text ?? '',
        decoration: const InputDecoration(
          icon: Icon(Icons.label),
          labelText: 'Tag',  // todo: i18n
        ),
        onSaved: (String value) => _text = value,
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
              widget.onSave(widget.tag == null ? TagEntity(_text) : widget.tag.copyWith(text: _text));
              Navigator.of(ctx).pop();
            }
          },
        ),
      ],
    );
  }
}
