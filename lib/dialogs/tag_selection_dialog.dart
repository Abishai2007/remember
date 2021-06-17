import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'package:repository_core/repository_core.dart';

import 'tag_edit_dialog.dart';

class TagSelectionDialog extends StatefulWidget {
  final List<TagEntity> tags;
  final Map<int, Verse> selection;

  const TagSelectionDialog({
    Key key,
    this.tags,
    this.selection,
  }) : super(key: key);

  @override
  State<StatefulWidget> createState() =>
      _TagSelectionDialogState(tags, selection);
}

class _TagSelectionDialogState extends State<TagSelectionDialog> {
  final List<TagEntity> tags;
  final Map<int, Verse> selection;
  Map<TagEntity, bool> values;

  _TagSelectionDialogState(this.tags, this.selection) {
    values = Map.fromEntries(
        tags.map((tag) => MapEntry(tag, _checkBoxValue(tag, selection))));
  }

  @override
  Widget build(BuildContext ctx) {
    return AlertDialog(
      contentPadding: EdgeInsets.only(top: 16),
      content: SingleChildScrollView(
        child: ListBody(
          children: _tiles(ctx, tags, selection),
        ),
      ),
      actions: <Widget>[
        IconButton(
          icon: Icon(
            Icons.new_label_outlined,
          ),
          onPressed: () async {
            await showDialog<int>(
                context: ctx,
                builder: (BuildContext context) => TagEditDialog(
                      onSave: (TagEntity tag) {
                        BlocProvider.of<TagsBloc>(ctx)
                            .add(EntitiesAdded<TagEntity>([tag]));
                        setState(() {
                          tags.add(tag);
                          values[tag] = true;
                        });
                      },
                    ));
          },
        ),
        IconButton(
          icon: Icon(Icons.save_rounded, color: Theme.of(ctx).colorScheme.primary,),
          onPressed: () {
            Navigator.of(ctx).pop(values);
          },
        ),
      ],
    );
  }

  Iterable<Widget> _tiles(
      BuildContext ctx, List<TagEntity> tags, Map<int, Verse> selection) {
    return tags
        .map((tag) => CheckboxListTile(
              title: Text(tag.text),
              tristate: true,
              value: values[tag],
              onChanged: (bool value) => setState(() => values[tag] = value),
            ))
        .toList();
  }

  bool _checkBoxValue(TagEntity tag, Map<int, Verse> selection) {
    if (selection.values.every((verse) => verse.tags.containsKey(tag.id)))
      return true;
    if (!selection.values.any((verse) => verse.tags.containsKey(tag.id)))
      return false;
    return null;
  }
}
