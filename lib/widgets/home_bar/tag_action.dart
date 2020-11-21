import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/entities/entities.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/verse_service.dart';
import 'package:repository_core/repository_core.dart';

class TagAction extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TagsBloc, EntitiesState<Tag>>(
        builder: (ctx, EntitiesState<Tag> state) {
      return IconButton(
        onPressed: () async {
          final tags = await showDialog<Map<Tag, bool>>(
              context: ctx,
              builder: (BuildContext context) {
                return TagSelectionDialog(ctx);
              });
          _tagSelection(ctx, tags);
        },
        icon: Icon(Icons.label),
      );
    });
  }


  _tagSelection(BuildContext ctx, Map<Tag, bool> tags) {
    // ignore: close_sinks
    final versesBloc = BlocProvider.of<VersesBloc>(ctx);
    // ignore: close_sinks
    final selectionBloc = BlocProvider.of<SelectionBloc>(ctx);
    selectionBloc.state.values.forEach((verse) {
      tags.forEach((tag, value) {
        if(value == true && !VerseService().hasTag(verse, tag)) {
          final updatedVerse = VerseService().addTag(verse, tag);
          versesBloc.add(EntityUpdated(updatedVerse));
          selectionBloc.add(SelectionEntryUpdated(updatedVerse));
        } else if(value == false && VerseService().hasTag(verse, tag)) {
          final updatedVerse = VerseService().removeTag(verse, tag);
          versesBloc.add(EntityUpdated(updatedVerse));
          selectionBloc.add(SelectionEntryUpdated(updatedVerse));
        }
      });
    });

  }
}

class TagSelectionDialog extends StatefulWidget {
  final BuildContext parentContext;

  const TagSelectionDialog(
    this.parentContext, {
    Key key,
  }) : super(key: key);

  @override
  State<StatefulWidget> createState() =>
      _TagSelectionDialogState(this.parentContext);
}

class _TagSelectionDialogState extends State<TagSelectionDialog> {
  final TagsBloc tagsBloc;
  final SelectionBloc selectionBloc;
  Map<Tag, bool> values;

  _TagSelectionDialogState(BuildContext parentContext)
      : tagsBloc = BlocProvider.of<TagsBloc>(parentContext),
        selectionBloc = BlocProvider.of<SelectionBloc>(parentContext) {
    final tags = (tagsBloc.state as EntitiesLoadSuccess<Tag>).entities;
    final selection = selectionBloc.state;
    values = Map.fromEntries(
        tags.map((tag) => MapEntry(tag, _checkBoxValue(tag, selection))));
  }

  @override
  Widget build(BuildContext ctx) {
    final tags = (tagsBloc.state as EntitiesLoadSuccess<Tag>).entities;
    final selection = selectionBloc.state;
    return AlertDialog(
      contentPadding: EdgeInsets.only(top: 16),
      content: SingleChildScrollView(
        child: ListBody(
          children: _tiles(ctx, tags, selection),
        ),
      ),
      actions: <Widget>[
        TextButton(
          child: Text('Abbrechen'),
          onPressed: () {
            Navigator.of(ctx).pop();
          },
        ),
        TextButton(
          child: Text('Anwenden'),
          onPressed: () {
            Navigator.of(ctx).pop(values);
          },
        ),
      ],
    );
  }

  Iterable<Widget> _tiles(
      BuildContext ctx, List<Tag> tags, Map<int, Verse> selection) {
    return tags
        .map((tag) => CheckboxListTile(
              title: Text(tag.text),
              tristate: true,
              value: values[tag],
              onChanged: (bool value) => setState(() => values[tag] = value),
            ))
        .toList();
  }

  bool _checkBoxValue(Tag tag, Map<int, Verse> selection) {
    if (selection.values.every((verse) => verse.tags.containsKey(tag.id))) return true;
    if (!selection.values.any((verse) => verse.tags.containsKey(tag.id))) return false;
    return null;
  }
}
