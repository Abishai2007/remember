import 'package:flutter/material.dart';
import 'package:app_core/app_core.dart';
import 'package:repository/repository.dart';

import '../../dialogs/dialogs.dart';
import '../widgets.dart';

typedef OnSaveCallback<T extends Entity> = Function(
    BuildContext context, T entity);

// Parent class for all edit screens
// abstract class EditScreen<T extends Entity> extends StatefulWidget {}

abstract class EntityForm<T extends Entity> extends BaseForm {
  final OnSaveCallback<T> onSave;
  final OnSaveCallback<T>? onDelete;
  final T? entity;

  const EntityForm({
    super.key,
    required this.onSave,
    this.onDelete,
    this.entity,
    super.poppable,
  });
}

abstract class EntityFormState<T extends Entity, W extends EntityForm<T>>
    extends BaseFormState<W> {
  void saveForm() async {
    if (formKey.currentState!.validate()) {
      formKey.currentState!.save();
      try {
        final result =
            widget.entity != null ? updatedEntity() : createdEntity();
        setState(() {
          isUpdating = true;
        });
        final nav = Navigator.of(context);
        await widget.onSave(context, result);
        if (widget.poppable) nav.pop();
      } on MessageException catch (e) {
        setState(() {
          errors = e.messages;
        });
      } finally {
        setState(() {
          isUpdating = false;
        });
      }
    }
  }

  void deleteEntity() async {
    if (widget.onDelete != null) {
      try {
        final nav = Navigator.of(context);
        setState(() {
          isUpdating = true;
        });
        await widget.onDelete!(context, widget.entity!);
        if (widget.poppable) nav.pop();
      } on MessageException catch (e) {
        setState(() {
          errors = e.messages;
        });
      } finally {
        setState(() {
          isUpdating = false;
        });
      }
    }
  }

  T updatedEntity();

  T createdEntity();

  IconButton btnDelete(BuildContext context) {
    return IconButton(
        tooltip: L10n.of(context).t8('Button.delete'),
        icon: const Icon(Icons.delete),
        onPressed: () {
          ConfirmDialog(
            titleL10nKey: 'Button.delete',
            confirmL10nKey: 'Button.delete',
            onConfirm: () => deleteEntity(),
          ).show(context);
        });
  }

  IconButton btnCancel(BuildContext ctx) {
    return IconButton(
        tooltip: L10n.of(context).t8('Button.cancel'),
        icon: const Icon(Icons.close_rounded),
        onPressed: () {
          if (widget.poppable) Navigator.of(context).pop();
        });
  }
}
