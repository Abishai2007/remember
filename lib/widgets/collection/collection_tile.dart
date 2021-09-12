import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/beamer/app_location.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/collections/collections.dart';
import 'package:remem_me/routers/app_route_path.dart';
import 'package:remem_me/widgets/collection/collection.dart';

/// Layout for displaying a collection in a list
class CollectionTile extends StatelessWidget {
  CollectionTile(this.collection);

  final Collection collection;

  @override
  Widget build(BuildContext ctx) {
    return GestureDetector(
      onTap: () {
        BlocProvider.of<NavigationCubit>(ctx).go(CollectionsPath(id: collection.id));
      },
      onLongPress: () {},
      child: _card(ctx),
    );
  }

  Widget _card(BuildContext ctx) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: CollectionContent(collection, collapsed: true),
    );
  }

  CachedNetworkImage _image() {
    return CachedNetworkImage(
      imageUrl: collection.image!,
    );
  }


}
