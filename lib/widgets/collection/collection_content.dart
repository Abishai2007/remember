import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/models/collections/collections.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../util/util.dart';
import '../widgets.dart';

/// Layout for displaying a collection in a list
class CollectionContent extends StatelessWidget {
  const CollectionContent(this.collection,
      {super.key, this.hasFixedHeight = false});

  final Collection collection;
  final bool hasFixedHeight;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.max,
      children: [
        if (collection.image != null)
          AspectRatio(
              aspectRatio: 4 / 3,
              child: Stack(children: [
                Opacity(
                    opacity: 0.3, child: const SvgAsset('app_logo_grey_4_3')),
                Image.network(
                  collection.image!,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                  errorBuilder: (ctx, err, stack) => const SizedBox.shrink(),
                ),
                if (hasFixedHeight)
                  Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black26,
                                Colors.black26,
                                Colors.black26,
                              ],
                            ),
                          ),
                          padding:
                              const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 4.0),
                          child: Text(
                            collection.name,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  color: Colors.white,
                                ),
                          ))),
              ])),
        const SizedBox(height: 8.0),
        _topInfoRow(context),
        const SizedBox(height: 8.0),
        if (collection.description.isNotEmpty)
          hasFixedHeight
              ? Expanded(
                  child: _descriptionFixedHeight(context),
                )
              : _descriptionProperHeight(context)
        else
          const SizedBox.shrink(),
        const Divider(
          thickness: 1.0,
          height: 0,
        ),
        _bottomInfoRow(context),
      ],
    );
  }

  Widget _descriptionProperHeight(BuildContext ctx) {
    return Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: SizedBox(
          width: double.infinity,
          child: Typogram(text: collection.description),
        ));
  }

  Widget _descriptionFixedHeight(BuildContext ctx) {
    return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: LayoutBuilder(builder: (context, constraints) {
          return Stack(children: [
            ClipRect(
                child: SizedBox(
                    height: constraints.maxHeight,
                    width: double.infinity,
                    child: OverflowBox(
                        maxHeight: double.infinity,
                        alignment: Alignment.topCenter,
                        child: Typogram(
                          text: collection.description,
                          overflow: TextOverflow.clip,
                        )))),
            Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                height: 24, // Height of the fade gradient
                child: Container(
                    decoration: BoxDecoration(
                        gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                      Theme.of(context)
                          .scaffoldBackgroundColor
                          .withValues(alpha: 0.0),
                      Theme.of(context).scaffoldBackgroundColor.withValues(alpha: 0.9),
                    ])))),
          ]);
        }));
  }

  Widget _topInfoRow(BuildContext ctx) {
    return Row(
      children: [
        const SizedBox(width: 16.0),
        _infoItem(ctx, Icons.menu_book_sharp,
            L10n.of(ctx).t8('Verses.count', [collection.size.toString()])),
        const SizedBox(width: 16.0),
        _infoItem(ctx, Icons.person_outline, collection.publisher.name,
            flex: 2),
        const SizedBox(width: 16.0),
      ],
    );
  }

  Widget _bottomInfoRow(BuildContext ctx) {
    return SizedBox(
      height: 52,
      child: Row(
        children: [
          const SizedBox(width: 16.0),
          _infoItem(ctx, Icons.calendar_today_rounded,
              collection.created.yMMMd(L10n.of(ctx).locale)),
          const SizedBox(width: 16.0),
          _infoItem(ctx, Icons.language_rounded,
              localeNameOf(ctx, collection.publisher.language.toString())),
          // todo: flutter_localized_locales
          const SizedBox(width: 16.0),
          _infoItem(
              ctx, Icons.download_rounded, collection.downloads.toString(),
              trailing: _link()),
          const SizedBox(width: 8.0),
        ],
      ),
    );
  }

  Widget? _link() {
    return collection.website != null && collection.website!.startsWith('http')
        ? IconButton(
            visualDensity: VisualDensity.compact,
            splashRadius: 28,
            alignment: Alignment.centerRight,
            icon: const Icon(Icons.link_rounded),
            tooltip: collection.website,
            onPressed: () async {
              final url = Uri.parse(collection.website!);
              if (await canLaunchUrl(url)) {
                await launchUrl(url);
              }
            })
        : null;
  }

  Widget _infoItem(BuildContext ctx, IconData icon, String text,
      {int flex = 1, Widget? trailing}) {
    return Expanded(
        flex: flex,
        child: Row(
          children: [
            Icon(icon,
                size: 16.0, color: Theme.of(ctx).textTheme.bodySmall!.color),
            const SizedBox(width: 4.0),
            Expanded(
                child: Text(
              text,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  color: Theme.of(ctx)
                      .textTheme
                      .bodyMedium!
                      .color!
                      .withValues(alpha: 0.64)),
            )),
            if (trailing != null) trailing,
          ],
        ));
  }
}
