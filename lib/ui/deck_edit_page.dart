import 'package:flutter/material.dart';
import 'package:moor/moor.dart';
import 'package:remem_me/database/database.dart';
import 'package:remem_me/repository/deck_repository.dart';

import 'edit_state.dart';

class DeckEditPage extends StatefulWidget {
  DeckEditPage({this.deck});

  final DecksCompanion deck;

  @override
  _DeckEditState createState() {
    return _DeckEditState(deck);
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

  DecksCompanion deck;

  @override
  List<Widget> fields(BuildContext ctx) => [
        textField(ctx, 'title', deck.title.value, validatorNotEmpty),
        textField(ctx, 'languageRef', deck.languageRef.value, validatorNotEmpty),
        textField(ctx, 'languagePsg', deck.languagePsg.value, validatorNotEmpty),
        // _textField(ctx, 'published', deck.published, null),
        textField(ctx, 'tag', deck.tag.value, null),
        textField(ctx, 'description', deck.description.value, null),
        textField(ctx, 'website', deck.website.value, null),
      ];

  @override
  Future<bool> save() async {
    deck = deck.copyWith(
      title: value('title'),
      languageRef: value('languageRef'),
      languagePsg: value('languagePsg'),
      // deck.published = _fieldKeys['published'].currentState.value;
      tag: value('tag'),
      description: value('description'),
      website: value('website'),
    );

    if (deck.id.present) {
      return DeckRepository.instance.update(deck);
    } else {
      return (await DeckRepository.instance.insert(deck)) > 0;
    }
  }
}
