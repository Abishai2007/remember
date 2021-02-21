import 'package:flutter/material.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/widgets/widgets.dart';
import 'package:collections/collections.dart';

import 'collection.dart';


class CollectionsList extends StatelessWidget {
  const CollectionsList({Key key, @required this.collections}) : super(key: key);

  final List<Collection> collections;

  @override
  Widget build(BuildContext ctx) {
    return ListView.builder(
      itemCount: collections.length,
      itemBuilder: (BuildContext context, int index) {
        final collection = collections[index];
        return CollectionTile(
          collection: collection,
        );
      },
    );
  }
}
