import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/selection/selection.dart';
import 'package:remem_me/l10n.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/routes.dart';
import 'package:remem_me/utils/date.dart';
import 'package:collections/collections.dart';

import '../widgets.dart';

/// Layout for displaying a collection in a list
class CollectionTile extends StatelessWidget {
  CollectionTile({
    @required this.collection,
  });

  final Collection collection;

  @override
  Widget build(BuildContext ctx) {
    // todo: inject SelectionBloc in route
    return BlocBuilder<SelectionBloc, SelectionState>(
        builder: (context, state) {
      return GestureDetector(
          onTap: () {},
          onLongPress: () {},
          child: ListTile(
              tileColor: state.selection.keys.contains(collection.id)
                  ? Theme.of(ctx).selectedRowColor
                  : Theme.of(ctx).scaffoldBackgroundColor,
              leading: SizedBox.fromSize(
                  size: Size.square(48.0),
                  child: null),
              title: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    // _indicator(ctx, collection.level),
                    Expanded(
                        child: Column(
                      children: <Widget>[
                        _description(ctx, collection),
                        // _tags(ctx, collection),
                        Divider(thickness: 1.0, height: 1.0, color: Theme.of(ctx).backgroundColor)
                      ],
                    ))
                  ])));
    });
  }

/*  Widget _tags(BuildContext ctx, Collection collection) {
    return Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: collection.tags.values
              .map((tag) => Container(
                  decoration: BoxDecoration(
                    color: Theme.of(ctx).backgroundColor,
                    borderRadius: BorderRadius.only(topLeft: Radius.circular(4.0), topRight: Radius.circular(4.0)),
                  ),
                  padding: EdgeInsets.symmetric(vertical: 2.0, horizontal: 6.0),
                  margin: EdgeInsets.only(left: 6.0),
                  child:
                      Text(tag ?? '', style: Theme.of(ctx).textTheme.overline)))
              .toList(),
        );
  }*/


  Widget _description(BuildContext ctx, Collection collection) {
    return Container(
        padding: EdgeInsets.fromLTRB(
            0.0, 16.0, 0.0, 16.0),
        child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Column(children: <Widget>[
                Text(collection.name, style: Theme.of(ctx).textTheme.subtitle1),
                SizedBox(height: 4.0),
                Text((collection.description ?? ''),
                    style: Theme.of(ctx).textTheme.bodyText2)
              ], crossAxisAlignment: CrossAxisAlignment.start),
              Column(children: <Widget>[
                Text(collection.accountName ?? '',
                    style: Theme.of(ctx).textTheme.bodyText2),
                SizedBox(height: 8.0),
                Text(collection.language,
                    style: Theme.of(ctx).textTheme.caption)
              ], crossAxisAlignment: CrossAxisAlignment.end),
            ]));
  }

}
