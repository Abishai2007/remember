import 'package:flutter/material.dart';
import 'package:remem_me/widgets/widgets.dart';
import 'package:repository_core/repository_core.dart';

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
      key: RememMeKeys.verseItem(verse.id),
      onDismissed: onDismissed,
      child: ListTile(
        onTap: onTap,
        leading: Checkbox(
          key: RememMeKeys.verseItemCheckbox(verse.id),
          value: verse.selected,
          onChanged: onCheckboxChanged,
        ),
        title: Hero(
          tag: '${verse.id}__heroTag',
          child: Container(
            width: MediaQuery.of(context).size.width,
            child: Text(
              verse.reference,
              key: RememMeKeys.verseItemTask(verse.id),
              style: Theme.of(context).textTheme.headline6,
            ),
          ),
        ),
        subtitle: verse.passage.isNotEmpty
            ? Text(
          verse.passage,
          key: RememMeKeys.verseItemNote(verse.id),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.subtitle1,
        )
            : null,
      ),
    );
  }
}