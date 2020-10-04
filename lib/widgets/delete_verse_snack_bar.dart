import 'package:flutter/material.dart';
import 'package:repository_core/repository_core.dart';
import '../localization.dart';

class DeleteVerseSnackBar extends SnackBar {
  final RememMeLocalizations localizations;

  DeleteVerseSnackBar({
    Key key,
    @required Verse verse,
    @required VoidCallback onUndo,
    @required this.localizations,
  }) : super(
    key: key,
    content: Text(
      localizations.verseDeleted,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    ),
    duration: Duration(seconds: 2),
    action: SnackBarAction(
      label: localizations.undo,
      onPressed: onUndo,
    ),
  );
}
