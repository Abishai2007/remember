import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/widgets/box/box.dart';

class TipTile extends StatelessWidget {
  final void Function()? onClose;

  const TipTile({super.key, this.onClose});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          minVerticalPadding: 0.0,
          contentPadding: const EdgeInsets.fromLTRB(8.0, 0.0, 8.0, 0.0),
          horizontalTitleGap: 12.0,
          leading: SizedBox.square(
            dimension: 48.0,
            child: const Icon(Icons.info_outline_rounded),
          ),
          title: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(L10n.of(context).t8('Tip.verse.select'),
                    style: Theme.of(context).textTheme.labelSmall),
              ],
            ),
          ),
          trailing: this.onClose != null
              ? SizedBox.square(
                  dimension: 48.0,
                  child: IconButton(
                      icon: const Icon(Icons.close_rounded), onPressed: onClose))
              : null,
        ),
        const VerseDivider(),
      ],
    );
  }
}
