import 'package:cached_network_image/cached_network_image.dart';
import 'package:collections/collections.dart';
import 'package:flutter/material.dart';
import 'package:time_machine/time_machine_text_patterns.dart';
import 'package:intl/intl.dart'; //for date format

import '../../l10n.dart';
import '../svg.dart';

/// Layout for displaying a collection in a list
class CollectionTile extends StatelessWidget {
  CollectionTile({
    @required this.collection,
  });

  final Collection collection;

  @override
  Widget build(BuildContext ctx) {
    return GestureDetector(
      onTap: () {},
      onLongPress: () {},
      child: _card(ctx),
    );
  }

  Widget _card(BuildContext ctx) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          ListTile(
            title: Text(collection.name),
            subtitle: _topInfoRow(ctx),
          ),
          collection.description != null && collection.description.isNotEmpty
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(16.0, 0.0, 16.0, 16.0),
                  child: Text(collection.description,
                      style: TextStyle(
                          color: Theme.of(ctx).textTheme.caption.color)))
              : SizedBox.shrink(),
          Divider(
            height: 0,
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: _bottomInfoRow(ctx),
          ),
          /*ButtonBar(
            alignment: MainAxisAlignment.start,
            children: [
              FlatButton(
                textColor: const Color(0xFF6200EE),
                onPressed: () {
                  // Perform some action
                },
                child: const Text('ACTION 1'),
              ),
              FlatButton(
                textColor: const Color(0xFF6200EE),
                onPressed: () {
                  // Perform some action
                },
                child: const Text('ACTION 2'),
              ),
            ],
          ),*/
          Image.asset('assets/card-sample-image.jpg'),
          Image.asset('assets/card-sample-image-2.jpg'),
        ],
      ),
    );
  }

  Widget _tile(BuildContext ctx) {
    return ListTile(
        // tileColor: Theme.of(ctx).scaffoldBackgroundColor,
        leading: SizedBox.fromSize(size: Size.square(48.0), child: _leading()),
        title: Text(collection.name, overflow: TextOverflow.ellipsis),
        isThreeLine: true,
        subtitle: Column(
          children: [
            Text(
              collection.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            Row(
              children: [
                Row(
                  children: [
                    Icon(Icons.menu_book_sharp, size: 20.0),
                    SizedBox(width: 8.0),
                    Text(L10ns.of(ctx)
                        .t8('verses_num', [collection.size.toString()]))
                    // todo: i18n
                  ],
                ),
                SizedBox(width: 16.0),
                Row(
                  children: [
                    Icon(Icons.person_outline, size: 20.0),
                    SizedBox(width: 8.0),
                    Text(collection.publisher.name)
                    // todo: i18n
                  ],
                ),
              ],
            ),
            Divider(
                thickness: 1.0,
                height: 16.0,
                color: Theme.of(ctx).backgroundColor)
          ],
        ));
  }

  Widget _leading() {
    final layers = <Widget>[];
    layers.add(_placeholder());
    if (collection.image != null) {
      layers.add(_image());
    }
    return ClipRRect(
        borderRadius: BorderRadius.all(Radius.circular(4.0)),
        child: Stack(
          children: layers,
        ));
  }

  CachedNetworkImage _image() {
    return CachedNetworkImage(
      imageUrl: collection.image,
    );
  }

  Widget _topInfoRow(BuildContext ctx) {
    return Row(
      children: [
        _infoItem(ctx, Icons.menu_book_sharp,
            L10ns.of(ctx).t8('verses_num', [collection.size.toString()])),
        SizedBox(width: 16.0),
        _infoItem(ctx, Icons.person_outline, collection.publisher.name),
      ],
    );
  }

  Widget _bottomInfoRow(BuildContext ctx) {
    return Row(
      children: [
        _infoItem(
            ctx,
            Icons.calendar_today_rounded,
            DateFormat.yMMMd(L10ns.of(ctx).locale.toString())
                .format(collection.created.toDateTimeUnspecified())),
        SizedBox(width: 16.0),
        _infoItem(ctx, Icons.language_rounded, collection.publisher.language),
        // todo: flutter_localized_locales
        SizedBox(width: 16.0),
        _infoItem(
            ctx,
            Icons.download_rounded,
            L10ns.of(ctx)
                .t8('collection_downloads', [collection.downloads.toString()])),
      ],
    );
  }

  Widget _infoItem(BuildContext ctx, IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16.0, color: Theme.of(ctx).textTheme.caption.color),
        SizedBox(width: 4.0),
        Text(text)
      ],
    );
  }

  SvgAsset _placeholder() => SvgAsset('app_logo');
}
