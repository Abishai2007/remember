import 'package:flutter/material.dart';
import 'package:app_core/app_core.dart';
import 'package:flutter/services.dart';
import 'package:remem_me/widgets/form/form.dart';
import 'package:remem_me/widgets/loading_indicator.dart';
import 'package:repository/repository.dart';

import '../util/build_context.dart';
import 'confirm_dialog.dart';

class DeckPublishDialog extends EntityForm<DeckEntity> {
  final String tagText;

  const DeckPublishDialog(
      {super.key,
      required super.onSave,
      super.onDelete,
      required this.tagText,
      DeckEntity? deck})
      : super(entity: deck);

  @override
  State<StatefulWidget> createState() {
    return _DeckPublishDialogState();
  }
}

/// Dialog for editing the name of a deck
class _DeckPublishDialogState
    extends EntityFormState<DeckEntity, DeckPublishDialog> {
  final _imageKey = GlobalKey<FormFieldState>();

  String? _name;
  String? _description;
  String? _website;
  String? _image;

  @override
  Widget build(BuildContext ctx) {
    return AlertDialog(
      insetPadding: const EdgeInsets.all(16.0),
      title: Text(L10n.of(ctx).t8('Deck.publish')),
      contentPadding: EdgeInsets.all(12.0),
      content: SizedBox(
          width: MediaQuery.of(context).size.width,
          child: Stack(children: [
            Form(
                key: formKey,
                child: SingleChildScrollView(
                    child: Column(children: [
                  Row(
                    children: [
                      SizedBox(width: 12.0),
                      Icon(Icons.label_rounded,
                        color: Theme.of(context).colorScheme.onSurfaceVariant),
                      SizedBox(width: 12.0),
                      Text(
                        widget.tagText,
                        style: TextStyle(
                            color: Theme.of(context)
                                .textTheme
                                .bodyMedium!
                                .color!
                                .withValues(alpha: 0.64)),
                      ),
                    ],
                  ),
                  SizedBox(height: 16.0),
                  ...fields(ctx),
                ]))),
            if (isUpdating) const Positioned.fill(child: LoadingIndicator()),
          ])),
      actions: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (widget.entity != null)
              IconButton.filledTonal(
                style: IconButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.tertiaryContainer,
                  foregroundColor: Theme.of(context).colorScheme.tertiary,
                ),
                tooltip: L10n.of(ctx).t8('Deck.retract'),
                icon: const Icon(Icons.public_off_rounded),
                onPressed: () {
                  ConfirmDialog(
                    titleL10nKey: 'Deck.retract',
                    confirmL10nKey: 'Deck.retract',
                    summaryL10nKey: 'Deck.retractWarning',
                    onConfirm: deleteEntity,
                  ).show(ctx);
                },
              ),
            Expanded(child: SizedBox.shrink()),
            IconButton.filled(
              tooltip: L10n.of(ctx).t8('Deck.publish'),
              icon: Icon(
                Icons.public_rounded,
              ),
              onPressed: saveForm,
            ),
          ],
        ),
      ],
    );
  }

  @override
  List<Widget> fields(BuildContext ctx) {
    return super.fields(ctx)
      ..addAll([
        StringInput(
          l10nKey: 'Deck.name',
          initialValue: widget.entity?.name,
          autofocus: widget.entity == null,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          validator: Validators.compose([
            Validators.error<String?>(errors['name'], _name),
            Validators.required<String?>(ctx),
            Validators.minLength(ctx, 3),
            Validators.maxLength(ctx, 500)
          ]),
          onSaved: (value) => _name = value,
          onFieldSubmitted: (_) => saveForm(),
        ),
        SizedBox(height: spacing),
        Typograph(
          l10nKey: 'Deck.summary',
          minLines: 3,
          maxLines: null,
          initialValue: widget.entity?.description,
          autofocus: widget.entity == null,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          validator: Validators.compose([
            Validators.error<String?>(errors['description'], _description),
            Validators.required<String?>(ctx),
            Validators.minLength(ctx, 10),
            Validators.maxLength(ctx, 5000)
          ]),
          onSaved: (value) => _description = value,
          onFieldSubmitted: (_) => saveForm(),
        ),
        SizedBox(height: spacing),
        StringInput(
          l10nKey: 'Deck.website',
          initialValue: widget.entity?.website,
          autofocus: widget.entity == null,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          validator: Validators.compose([
            Validators.url(ctx),
            Validators.error<String?>(errors['website'], _website),
            Validators.maxLength(ctx, 500)
          ]),
          onSaved: (value) => _website = value,
          onFieldSubmitted: (_) => saveForm(),
        ),
        SizedBox(height: spacing),
        StringInput(
          fieldKey: _imageKey,
          l10nKey: 'Deck.image',
          initialValue: widget.entity?.image,
          inputFormatters: [
            FilteringTextInputFormatter.deny(RegExp(' ')),
          ],
          validator: Validators.compose([
            Validators.url(context),
            Validators.maxLength(context, 1500),
          ]),
          onSaved: (value) => _image = value?.trim(),
          actionButton: IconButton(
              onPressed: () async {
                final result = await retrieveImage(context);
                if (result != null) _imageKey.currentState!.didChange(result);
              }, //
              icon: const Icon(Icons.image)),
        ),
      ]);
  }

  @override
  DeckEntity createdEntity() {
    return DeckEntity(
        name: _name!,
        description: _description!,
        website: _website,
        image: _image);
  }

  @override
  DeckEntity updatedEntity() {
    return widget.entity!.copyWith(
        name: _name,
        description: _description,
        website: _website,
        image: _image,
        nullValues: [
          if (_website == null) 'website',
          if (_image == null) 'image',
        ]);
  }
}
