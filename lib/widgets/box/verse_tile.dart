import 'package:flutter/material.dart';
import 'package:app_core/app_core.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/widgets/box/box.dart';

import '../../blocs/current_account/current_account.dart';
import '../../services/verse_service.dart';

/// Layout for displaying a verse in a list
class VerseTile extends StatelessWidget {
  /// Calculates the exact height of a [VerseTile] for a given [Verse].
  ///
  /// This is used by [BaseVersesList] to implement `itemExtentBuilder` for
  /// performance. The layout of this widget and this calculation must be
  /// kept in sync.
  ///
  /// - [f]: The `textScaleFactor` from the [ZoomCubit].
  /// - [v]: The [Verse] object used to determine the tile's content and size.
  static double verseHeight(double f, Verse v) {
    return (v.source == null || v.source!.isEmpty) &&
                (v.topic == null || v.topic!.isEmpty) ||
            v.tags.isEmpty
        ? 14.0 + (23.0 * f).ceilToDouble() + (20.0 * f).ceilToDouble() // reduced size
        : 9.0 + (23.0 * f).ceilToDouble() + (20.0 * f).ceilToDouble() + (17.0 * f).ceilToDouble(); // full size
  }

  final Verse verse;
  final double height;
  final void Function() onTap;
  final void Function() onLongPress;
  final Color? tileColor;
  final Widget? verseBadge;
  final bool selected;

  const VerseTile(
      {super.key,
      required this.verse,
      required this.height,
      required this.onTap,
      required this.onLongPress,
      this.tileColor,
      this.verseBadge,
      this.selected = false});

  @override
  Widget build(BuildContext context) {
    // Cache theme colors to avoid repeated lookups
    final colorScheme = Theme.of(context).colorScheme;
    return SizedBox(
        height: height,
        child: Column(children: [
          Expanded(
              child: ListTile(
            minVerticalPadding: 0.0,
            horizontalTitleGap: 12.0,
            contentPadding: const EdgeInsets.symmetric(horizontal: 8.0),
            tileColor: colorScheme.surfaceContainerLowest,
            splashColor: colorScheme.surfaceContainerHigh,
            leading: SizedBox.square(dimension: 48.0, child: verseBadge),
            titleAlignment: ListTileTitleAlignment.titleHeight,
            title: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const SizedBox(height: 4.0),
                  _VerseDescription(verse: verse),
                  _VerseTags(verse: verse),
                ]),
            onTap: () => onTap(),
            onLongPress: () => onLongPress(),
            selected: selected,
          )),
          const VerseDivider(),
        ]));
  }
}

// Optimized widgets to reduce rebuilds
class _VerseDescription extends StatelessWidget {
  const _VerseDescription({required this.verse});

  final Verse verse;

  @override
  Widget build(BuildContext context) {
    final fromToday = FromToday(L10n.of(context));
    final subtitle = VerseService().subtitle(verse);
    final source = verse.source ?? '';
    final due = fromToday.format(verse.due);
    final textTheme = Theme.of(context).textTheme;
    final refDirection = I<CurrentAccount>().langRefDirection;

    return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Expanded(
            child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    VerseService().title(verse),
                    textDirection: refDirection,
                    style: textTheme.titleMedium?.copyWith(height: 0.0),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 2.0),
                    Text(
                      subtitle,
                      textDirection: refDirection,
                      style: textTheme.bodyMedium?.copyWith(height: 0.0),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    )
                  ]
                ]),
          ),
          ConstrainedBox(
            constraints:
                BoxConstraints(maxWidth: MediaQuery.of(context).size.width / 4),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  if (source.isNotEmpty)
                    Text(source,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyMedium),
                  if (source.isNotEmpty && due.isNotEmpty)
                    const SizedBox(height: 4.0),
                  if (due.isNotEmpty)
                    Text(due,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          letterSpacing: -0.5,
                        ))
                ]),
          ),
        ]);
  }
}

class _VerseTags extends StatelessWidget {
  const _VerseTags({required this.verse});

  final Verse verse;

  @override
  Widget build(BuildContext context) {
    if (verse.tags.isEmpty) {
      return const SizedBox(height: 8.0);
    }

    final theme = Theme.of(context);
    final tagColor = theme.brightness == Brightness.light
        ? theme.colorScheme.outlineVariant.withValues(alpha: 0.5)
        : theme.colorScheme.outlineVariant;

    return Padding(
      padding: const EdgeInsets.only(top: 2.0, bottom: 1.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              reverse: true,
              //physics: const NeverScrollableScrollPhysics(),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: verse.tags.values
                    .map((tag) => Container(
                        decoration: BoxDecoration(
                          color: tagColor,
                          borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(4.0),
                              topRight: Radius.circular(4.0)),
                        ),
                        padding: const EdgeInsets.fromLTRB(6.0, 0.0, 6.0, 0.0),
                        margin: const EdgeInsets.only(left: 6.0),
                        child: Text(tag ?? '',
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                            style: theme.textTheme.bodySmall?.copyWith(
                              letterSpacing: -0.5,
                              height: 0.0,
                            ))))
                    .toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
