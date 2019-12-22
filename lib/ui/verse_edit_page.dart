import 'package:flutter/material.dart';
import 'package:moor/moor.dart';
import 'package:remem_me/database/database.dart';
import 'package:remem_me/repository/verse_repository.dart';

import 'edit_state.dart';

/// Navigation endpoint for editing/creating a verses
/// Creates and keeps a layout state needed for controlling the form fields
class VerseEditPage extends StatefulWidget {
  VerseEditPage({this.verse, this.deckId});

  final Verse verse;
  final int deckId;

  @override
  _VerseEditState createState() {
    return _VerseEditState(verse: verse, deckId: deckId);
  }
}

/// State to keep track of changes to the form fields
class _VerseEditState extends EditState<VerseEditPage> {
  _VerseEditState({this.verse, this.deckId})
      : super(
            entityName: 'Verse',
            propertyNames: ['reference', 'source', 'topic', 'passage'],
            action: verse.id == null ? 'add' : 'edit');

  final Verse verse;
  final int deckId;

  @override
  List<Widget> fields(BuildContext ctx) => [
        textField(ctx, 'reference', verse.reference, validatorNotEmpty),
        textField(ctx, 'source', verse.source, null),
        textField(ctx, 'topic', verse.topic, null),
        textArea(ctx, 'passage', verse.passage, validatorNotEmpty),
      ];

  @override
  Future<bool> save() async {
    final companion = VersesCompanion(
      reference: value('reference'),
      source: value('source'),
      topic: value('topic'),
      passage: value('passage'),
    );

    if (verse.id != null) {
      return VerseRepository.instance.update(companion.copyWith(id: Value(verse.id)));
    } else {
      return (await VerseRepository.instance.insert(companion)) > 0;
    }
  }
}
