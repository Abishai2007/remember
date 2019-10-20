import 'package:flutter/material.dart';
import 'package:remem_me/model/collection.dart';
import 'package:remem_me/model/verse.dart';
import 'package:remem_me/repository/verse_repository.dart';

import 'edit_state.dart';

/// Navigation endpoint for editing/creating a verses
/// Creates and keeps a layout state needed for controlling the form fields
class VerseEditPage extends StatefulWidget {
  VerseEditPage({this.verse, this.collection});

  final Verse verse;
  final Collection collection;

  @override
  _VerseEditState createState() {
    return _VerseEditState(verse ?? Verse(collectionId: collection.id));
  }
}

/// State to keep track of changes to the form fields
class _VerseEditState extends EditState<VerseEditPage> {
  _VerseEditState(this.verse)
      : super(
            entityName: 'Verse',
            propertyNames: ['reference', 'source', 'topic', 'passage'],
            action: verse.id == null ? 'add' : 'edit');

  final Verse verse;

  @override
  List<Widget> fields(BuildContext ctx) => [
        textField(ctx, 'reference', verse.reference, validatorNotEmpty),
        textField(ctx, 'source', verse.source, null),
        textField(ctx, 'topic', verse.topic, null),
        textArea(ctx, 'passage', verse.passage, validatorNotEmpty),
      ];

  @override
  Future<int> save() async {
    verse.reference = value('reference');
    verse.source = value('source');
    verse.topic = value('topic');
    verse.passage = value('passage');
    if (verse.id != null) {
      return VerseRepository.instance.update(verse);
    } else {
      return VerseRepository.instance.insert(verse);
    }
  }
}
