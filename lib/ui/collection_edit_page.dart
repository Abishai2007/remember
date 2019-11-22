import 'package:flutter/material.dart';
import 'package:remem_me/model/deck.dart';
import 'package:remem_me/repository/deck_repository.dart';

import 'edit_state.dart';

class DeckEditPage extends StatefulWidget {
  DeckEditPage({this.deck});

  final Deck deck;

  @override
  _DeckEditState createState() {
    return _DeckEditState(deck ?? Deck());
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
              'label',
              'description',
              'website',
            ],
            action: deck.id == null ? 'add' : 'edit');

  final Deck deck;

  @override
  List<Widget> fields(BuildContext ctx) => [
        textField(ctx, 'title', deck.title, validatorNotEmpty),
        textField(
            ctx, 'languageRef', deck.languageRef, validatorNotEmpty),
        textField(
            ctx, 'languagePsg', deck.languagePsg, validatorNotEmpty),
        // _textField(ctx, 'published', deck.published, null),
        textField(ctx, 'label', deck.label, null),
        textField(ctx, 'description', deck.description, null),
        textField(ctx, 'website', deck.website, null),
      ];

  @override
  Future<int> save() async {
    deck.title = value('title');
    deck.languageRef = value('languageRef');
    deck.languagePsg = value('languagePsg');
    // deck.published = _fieldKeys['published'].currentState.value;
    deck.label = value('label');
    deck.description = value('description');
    deck.website = value('website');

    if (deck.id != null) {
      return DeckRepository.instance.update(deck);
    } else {
      return DeckRepository.instance.insert(deck);
    }
  }
}
