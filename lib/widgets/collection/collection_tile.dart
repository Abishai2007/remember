import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/collections/collections.dart';
import 'package:remem_me/widgets/collection/collection.dart';

import '../../paths/paths.dart';

/// Layout for displaying a collection in a list or grid
class CollectionTile extends StatelessWidget {
  const CollectionTile(this.collection, {super.key});

  final Collection collection;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        I<NavigationCubit>().go(CollectionDetailPath(id: collection.id));
      },
      onLongPress: () {},
      child: _card(context),
    );
  }

  Widget _card(BuildContext ctx) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: CollectionContent(collection, hasFixedHeight: true),
    );
  }
}
