import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/widgets/box/box.dart';
import 'package:repository/repository.dart';

class TipRow extends StatelessWidget {
  final String l10nKey;
  final IconData icon;
  final String settingKey;
  const TipRow({super.key, required this.l10nKey, required this.icon, required this.settingKey});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Tooltip(
            message: L10n.of(context).t8('Tip.title'),
            child: Icon(icon)),
        const SizedBox(width: 20),
        Expanded(
            child: Text(
          L10n.of(context)
              .t8(l10nKey),
          style: Theme.of(context).textTheme.bodyMedium!.copyWith(
              color: Theme.of(context)
                  .textTheme
                  .bodyMedium!
                  .color!
                  .withOpacity(0.64)),
        )),
        Tooltip(
          message: L10n.of(context).t8('Tip.hide'),
          child: IconButton(
              icon: const Icon(Icons.close_rounded),
              onPressed: () =>
                  di<Settings>().putBool(settingKey, false)),
        ),
      ],
    );
  }

  static TipRow tooltip() {
    return const TipRow(
      l10nKey: kIsWeb ? 'Tip.tooltip.hover' : 'Tip.tooltip.press',
      icon: Icons.arrow_downward_rounded,
      settingKey: Settings.TIP_TOOLTIP_ON,
    );
  }

  static TipRow recover() {
    return const TipRow(
      l10nKey: 'Tip.verses.recover',
      icon: Icons.info_outline_rounded,
      settingKey: Settings.TIP_VERSES_RECOVER_ON,
    );
  }
}
