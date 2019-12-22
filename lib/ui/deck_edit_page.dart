import 'package:flutter/material.dart';
import 'package:moor/moor.dart';
import 'package:remem_me/database/database.dart' as db;
import 'package:remem_me/repository/deck_repository.dart';

import 'edit_state.dart';

class DeckEditPage extends StatefulWidget {
  DeckEditPage({this.deck});

  final db.Deck deck;

  @override
  _DeckEditState createState() {
    return _DeckEditState(deck ?? null);
  }
}

class _DeckEditState extends EditState<DeckEditPage> {
  _DeckEditState(this.deck)
      : super(
            entityName: 'Deck',
            propertyNames: [
              'title',
              'languageRef',
              'languagePsg',
              'published',
              'tag',
              'description',
              'website',
            ],
            action: deck.id == null ? 'add' : 'edit');

  final db.Deck deck;

  @override
  List<Widget> fields(BuildContext ctx) => [
        textField(ctx, 'title', deck.title, validatorNotEmpty),
        textField(ctx, 'languageRef', deck.languageRef, validatorNotEmpty),
        textField(ctx, 'languagePsg', deck.languagePsg, validatorNotEmpty),
        // _textField(ctx, 'published', deck.published, null),
        textField(ctx, 'tag', deck.tag, null),
        textField(ctx, 'description', deck.description, null),
        textField(ctx, 'website', deck.website, null),
      ];

  @override
  Future<bool> save() async {
    final companion = db.DecksCompanion(
      title: value('title'),
      languageRef: value('languageRef'),
      languagePsg: value('languagePsg'),
      // deck.published = _fieldKeys['published'].currentState.value;
      tag: value('tag'),
      description: value('description'),
      website: value('website'),
    );

    if (deck.id != null) {
      return DeckRepository.instance.update(companion.copyWith(id: Value(deck.id)));
    } else {
      return (await DeckRepository.instance.insert(companion)) > 0;
    }
  }
}
