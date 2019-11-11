import 'package:flutter/material.dart';
import 'package:remem_me/model/collection.dart';
import 'package:remem_me/repository/collection_repository.dart';

import 'edit_state.dart';

class CollectionEditPage extends StatefulWidget {
  CollectionEditPage({this.collection});

  final Collection collection;

  @override
  _CollectionEditState createState() {
    return _CollectionEditState(collection ?? Collection());
  }
}

class _CollectionEditState extends EditState<CollectionEditPage> {
  _CollectionEditState(this.collection)
      : super(
            entityName: 'Collection',
            propertyNames: [
              'title',
              'languageRef',
              'languagePsg',
              'published',
              'label',
              'description',
              'website',
            ],
            action: collection.id == null ? 'add' : 'edit');

  final Collection collection;

  @override
  List<Widget> fields(BuildContext ctx) => [
        textField(ctx, 'title', collection.title, validatorNotEmpty),
        textField(
            ctx, 'languageRef', collection.languageRef, validatorNotEmpty),
        textField(
            ctx, 'languagePsg', collection.languagePsg, validatorNotEmpty),
        // _textField(ctx, 'published', collection.published, null),
        textField(ctx, 'label', collection.label, null),
        textField(ctx, 'description', collection.description, null),
        textField(ctx, 'website', collection.website, null),
      ];

  @override
  Future<int> save() async {
    collection.title = value('title');
    collection.languageRef = value('languageRef');
    collection.languagePsg = value('languagePsg');
    // collection.published = _fieldKeys['published'].currentState.value;
    collection.label = value('label');
    collection.description = value('description');
    collection.website = value('website');

    if (collection.id != null) {
      return CollectionRepository.instance.update(collection);
    } else {
      return CollectionRepository.instance.insert(collection);
    }
  }
}
