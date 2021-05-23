import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:message_core/message_core.dart';
import 'package:repository_core/repository_core.dart';

typedef OnSaveCallback<T extends Entity> = Function(T item);

class TagEditDialog extends StatefulWidget {
  const TagEditDialog({this.tag, this.onSave});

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
          icon: Icon(Icons.label_rounded),
          labelText: 'Tag', // todo: i18n
        ),
        onSaved: (String value) => _text = value,
        validator: (String value) {
          if (value.isEmpty) {
            return L10n.of(ctx).t8('edit_invalid'); // todo: i18n
          }
          return null;
        },
      ),
      actions: <Widget>[
        TextButton(
          child: Icon(Icons.save_rounded, color: Theme.of(ctx).colorScheme.primary,), //Text(L10ns.of(ctx).t8('ok')),
          onPressed: () async {
            final accountsState = BlocProvider.of<AccountsBloc>(ctx).state;
            if (_fieldKey.currentState.validate() &&
                accountsState is AccountsLoadSuccess) {
              _fieldKey.currentState.save();
              widget.onSave(widget.tag == null
                  ? TagEntity(_text,
                      included: true, account: accountsState.currentAccount.id)
                  : widget.tag.copyWith(text: _text));
              Navigator.of(ctx).pop();
            }
          },
        ),
      ],
    );
  }
}
