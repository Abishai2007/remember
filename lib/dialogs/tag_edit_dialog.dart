import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/blocs/current_account/current_account.dart';
import 'package:remem_me/widgets/form/form.dart';
import 'package:repository/repository.dart';

class TagEditDialog extends EntityForm<TagEntity> {
  const TagEditDialog({
    super.key,
    required super.onSave,
    TagEntity? tag,
  }) : super(entity: tag, poppable: true);

  @override
  State<StatefulWidget> createState() {
    return _TagEditDialogState();
  }
}

/// Dialog for editing the name of a tag
class _TagEditDialogState extends EntityFormState<TagEntity, TagEditDialog> {
  String? _text;

  @override
  Widget build(BuildContext ctx) {
    final title = widget.entity != null
        ? L10n.of(ctx).t8('Tag.edit')
        : L10n.of(ctx).t8('Tag.new');

    return AlertDialog(
      title: Text(title),
      contentPadding: const EdgeInsets.all(12.0),
      content: SizedBox(
        width: double.minPositive,
        child: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: fields(ctx),
            ),
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(L10n.of(ctx).t8('Button.cancel')),
        ),
        FilledButton(
          onPressed: saveForm,
          child: Text(L10n.of(ctx).t8('Button.save')),
        ),
      ],
    );
  }

  @override
  List<Widget> fields(BuildContext ctx) {
    return super.fields(ctx)
      ..addAll([
        StringInput(
          l10nKey: 'Tag.text',
          iconData: Icons.label_rounded,
          initialValue: widget.entity?.text,
          autofocus: widget.entity == null,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          validator: Validators.compose([
            Validators.error<String?>(errors['text'], _text),
            Validators.required<String?>(ctx),
            Validators.maxLength(ctx, 200),
          ]),
          onSaved: (value) => _text = value,
          onFieldSubmitted: (_) => saveForm(),
        ),
      ]);
  }

  @override
  TagEntity createdEntity() {
    return TagEntity(_text!, accountId: I<CurrentAccount>().state!.id);
  }

  @override
  TagEntity updatedEntity() {
    return widget.entity!.copyWith(text: _text);
  }
}
