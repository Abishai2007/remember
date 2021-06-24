import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/widgets/form/entity_form.dart';
import 'package:repository_core/repository_core.dart';

class DeckPublishDialog extends EntityForm<DeckEntity> {
  const DeckPublishDialog({OnSaveCallback onSave, DeckEntity deck})
      : super(onSave: onSave, entity: deck);

  @override
  State<StatefulWidget> createState() {
    return _DeckPublishDialogState();
  }
}

/// Dialog for editing the name of a deck
class _DeckPublishDialogState
    extends EntityFormState<DeckEntity, DeckPublishDialog> {
  String _name;
  String _description;
  String _website;
  String _image;

  @override
  Widget build(BuildContext ctx) {
    return AlertDialog(
      content: Form(
        key: formKey,
        child: null,
      ),
      actions: <Widget>[
        IconButton(
          icon: Icon(
            Icons.save_rounded,
            color: Theme.of(ctx).colorScheme.primary,
          ), //Text(L10ns.of(ctx).t8('ok')),
          onPressed: () {},
        ),
      ],
    );
  }

  @override
  List<Widget> fields(BuildContext ctx) {
    // TODO: implement fields
    throw UnimplementedError();
  }

  @override
  DeckEntity createdEntity() {
    // TODO: implement createdEntity
    throw UnimplementedError();
  }

  @override
  DeckEntity updatedEntity() {
    // TODO: implement updatedEntity
    throw UnimplementedError();
  }
}
