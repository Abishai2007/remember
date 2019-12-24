import 'package:flutter/material.dart';
import 'package:moor/moor.dart';
import 'package:remem_me/database/database.dart';
import 'package:remem_me/repository/verse_repository.dart';

import 'edit_state.dart';

/// Navigation endpoint for editing/creating a verses
/// Creates and keeps a layout state needed for controlling the form fields
class VerseEditPage extends StatefulWidget {
  VerseEditPage({this.verse});

  final VersesCompanion verse;

  @override
  _VerseEditState createState() {
    return _VerseEditState(verse: verse);
  }
}

/// State to keep track of changes to the form fields
class _VerseEditState extends EditState<VerseEditPage> {
  _VerseEditState({this.verse})
      : super(
            entityName: 'Verse',
            propertyNames: ['reference', 'source', 'topic', 'passage'],
            action: verse.id == null ? 'add' : 'edit');

  VersesCompanion verse;

  @override
  List<Widget> fields(BuildContext ctx) => [
        textField(ctx, 'reference', verse.reference.value, validatorNotEmpty),
        textField(ctx, 'source', verse.source.value, null),
        textField(ctx, 'topic', verse.topic.value, null),
        textArea(ctx, 'passage', verse.passage.value, validatorNotEmpty),
      ];

  @override
  Future<bool> save() async {
    verse = verse.copyWith(
      reference: value('reference'),
      source: value('source'),
      topic: value('topic'),
      passage: value('passage'),
    );

    if (verse.id.present) {
      return VerseRepository.instance.update(verse);
    } else {
      return (await VerseRepository.instance.insert(verse)) > 0;
    }
  }
}
