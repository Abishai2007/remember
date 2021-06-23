import 'package:flutter/material.dart';
import 'package:message_core/message_core.dart';
import 'package:repository_core/repository_core.dart';

typedef OnSaveCallback<T extends Entity> = Function(T entity);

// Parent class for all edit screens
// abstract class EditScreen<T extends Entity> extends StatefulWidget {}

abstract class EntityFormWidget<T extends Entity> extends StatefulWidget {
  final OnSaveCallback<T> onSave;
  final T entity;

  const EntityFormWidget({
    Key key,
    @required this.onSave,
    this.entity,
  }) : super(key: key);
}


abstract class EntityFormState<T extends Entity, W extends EntityFormWidget<T>> extends State<W> {
  final formKey = GlobalKey<FormState>();
  final spacing = 16.0;

  Map<String, List<String>> _errors = {};

  List<Widget> errorMessages(BuildContext ctx) {
    return _errors['messages'] != null
    ? [
    Text(_errors['messages'].join('\n'),
        style: Theme.of(ctx)
            .textTheme
            .bodyText1
            .copyWith(color: Theme.of(ctx).errorColor)),
    SizedBox(height: spacing),
    ]
        : [];
  }

  void saveForm() async {
    if (formKey.currentState.validate()) {
      formKey.currentState.save();
      final result = widget.entity != null ? updatedEntity() : createdEntity();
      try {
        await widget.onSave(result);
      } on MessageException catch (e) {
        setState(() {
          _errors = e.messages;
        });
      }
      // Navigator.pop(ctx, result);
    }
  }

  T updatedEntity();

  T createdEntity();

  List<Widget> fields(BuildContext ctx);

}
