import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:verses_app_core/verses_app_core.dart';
import 'package:verses_repository_core/verses_repository_core.dart';

class VerseItem extends StatelessWidget {
  final DismissDirectionCallback onDismissed;
  final GestureTapCallback onTap;
  final ValueChanged<bool> onCheckboxChanged;
  final Verse verse;

  VerseItem({
    Key key,
    @required this.onDismissed,
    @required this.onTap,
    @required this.onCheckboxChanged,
    @required this.verse,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ArchSampleKeys.verseItem(verse.id),
      onDismissed: onDismissed,
      child: ListTile(
        onTap: onTap,
        leading: Checkbox(
          key: ArchSampleKeys.verseItemCheckbox(verse.id),
          value: verse.complete,
          onChanged: onCheckboxChanged,
        ),
        title: Hero(
          tag: '${verse.id}__heroTag',
          child: Container(
            width: MediaQuery.of(context).size.width,
            child: Text(
              verse.task,
              key: ArchSampleKeys.verseItemTask(verse.id),
              style: Theme.of(context).textTheme.headline6,
            ),
          ),
        ),
        subtitle: verse.note.isNotEmpty
            ? Text(
                verse.note,
                key: ArchSampleKeys.verseItemNote(verse.id),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.subtitle1,
              )
            : null,
      ),
    );
  }
}
