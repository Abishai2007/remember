import 'package:flutter/material.dart';
import 'package:app_core/app_core.dart';
import 'package:remem_me/models/models.dart';

import '../../services/verse_service.dart';

/// Layout for displaying a verse in a list
class VerseTile extends StatelessWidget {
  static const _padding = 8.0;
  final Verse verse;
  final void Function()? onTap;
  final void Function()? onLongPress;
  final Color? tileColor;
  final Widget? verseBadge;

  const VerseTile(
      {Key? key,
      required this.verse,
      this.onTap,
      this.onLongPress,
      this.tileColor,
      this.verseBadge})
      : super(key: key);

  @override
  Widget build(BuildContext ctx) {
    return Column(
      children: [
        ListTile(
          minVerticalPadding: 0.0,
          horizontalTitleGap: _padding,
          contentPadding: const EdgeInsets.fromLTRB(_padding, 0.0, _padding, 0.0),
          tileColor: tileColor,
          leading: SizedBox.square(dimension: 48.0, child: verseBadge),
          title: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const SizedBox(height: 4.0),
                    _description(ctx, verse),
                    _tags(ctx, verse),
                  ]),
          onTap: () => onTap!(),
          onLongPress: () => onLongPress!(),
        ),
        _divider(ctx),
      ],
    );
  }

  Widget _description(BuildContext ctx, Verse verse) {
    FromToday fromToday = FromToday(L10n.of(ctx));
    return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                Text(
                  VerseService().title(verse),
                  style: Theme.of(ctx).textTheme.titleMedium,
                  // for fixed list item height
                  // overflow: TextOverflow.ellipsis,
                  // maxLines: 1,
                  // softWrap: false,
                ),
                const SizedBox(height: 2.0),
                Text(
                  VerseService().subtitle(verse),
                  style: Theme.of(ctx).textTheme.bodyMedium,
                  overflow: TextOverflow.fade,
                  // for fixed list item height:
                  // overflow: TextOverflow.ellipsis,
                  // maxLines: 1,
                  // softWrap: false,
                )
              ])),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: <Widget>[
            Text(verse.source ?? '', style: Theme.of(ctx).textTheme.bodyMedium),
            const SizedBox(height: 8.0),
            Text(fromToday.format(verse.due)!,
                style: Theme.of(ctx).textTheme.bodySmall)
          ]),
        ]);
  }

  Widget _tags(BuildContext ctx, Verse verse) {
    return verse.tags.isEmpty
        ? const SizedBox.square(dimension: _padding)
        : Padding(
            padding: const EdgeInsets.only(top: 2.0, bottom: 1.0),
            child: Wrap(
              alignment: WrapAlignment.end,
              verticalDirection: VerticalDirection.up,
              children: verse.tags.values
                  .map((tag) => Container(
                      decoration: BoxDecoration(
                        color: Theme.of(ctx)
                            .colorScheme
                            .onBackground
                            .withOpacity(0.12),
                        borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(4.0),
                            topRight: Radius.circular(4.0)),
                      ),
                      padding: const EdgeInsets.fromLTRB(6.0, 0.0, 6.0, 1.0),
                      margin: const EdgeInsets.only(left: 6.0),
                      child: Text(tag ?? '',
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          style: Theme.of(ctx).textTheme.labelSmall!.copyWith(
                              color: Theme.of(ctx)
                                  .textTheme
                                  .labelSmall!
                                  .color!
                                  .withOpacity(0.64)))))
                  .toList(),
            ),
          );
  }

  Widget _divider(BuildContext ctx) {
    return Divider(
        thickness: 1.0,
        height: 0.0,
        color: Theme.of(ctx).colorScheme.onBackground.withOpacity(0.12),
      indent: 64.0,
      endIndent: 8.0,
    );
  }
}
