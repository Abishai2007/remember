import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/widgets/box/box.dart';
import 'package:repository/repository.dart';

import '../../models/models.dart';

class TipTile extends StatelessWidget {
  /// Calculates the exact height of a [TipTile].
  ///
  /// This is used by [BaseVersesList] to implement `itemExtentBuilder` for
  /// performance. The layout of this widget and this calculation must be
  /// kept in sync.
  ///
  /// - [f]: The `textScaleFactor` from the [ZoomCubit].
  static double tipHeight(double f) {
    return 60.0 * f; // 3 lines
  }

  final Tip tip;
  final double? height;

  const TipTile(this.tip, {this.height, super.key});

  @override
  Widget build(BuildContext context) {
    Widget listTile = ListTile(
      minVerticalPadding: 0.0,
      contentPadding: const EdgeInsets.only(left: 8.0),
      horizontalTitleGap: 12.0,
      leading: Tooltip(
        message: L10n.of(context).t8('Tip.title'),
        child: SizedBox.square(
          dimension: 48.0,
          child: Center(child: tip.icon),
          //child: Icon(Icons.arrow_downward_rounded),
        ),
      ),
      title: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56.0),
          child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(L10n.of(context).t8(tip.l10nKey),
                    maxLines: height != null ? 3 : 5,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        color: Theme.of(context)
                            .textTheme
                            .bodyMedium!
                            .color!
                            .withValues(alpha: 0.64))),
              ])),
      trailing: SizedBox.square(
          dimension: 48.0,
          child: Tooltip(
            message: L10n.of(context).t8('Tip.hide'),
            child: IconButton(
                icon: const Icon(Icons.do_not_disturb_on_outlined),
                onPressed: () => I<Settings>().putBool(tip.settingKey, false)),
          )),
    );

    // Apply height constraint if provided
    if (height != null) {
      return SizedBox(
          height: height,
          child: Column(children: [
            Expanded(child: listTile),
            const VerseDivider(),
          ]));
    }

    return Column(
      children: [
        listTile,
        const VerseDivider(),
      ],
    );
  }
}
