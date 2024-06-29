import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/widgets/box/box.dart';
import 'package:repository/repository.dart';

class TipRow extends StatelessWidget {
  const TipRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Tooltip(
            message: L10n.of(context).t8('Tip.title'),
            child: const Icon(Icons.arrow_downward_rounded)),
        const SizedBox(width: 20),
        Expanded(
            child: Text(
          L10n.of(context)
              .t8(kIsWeb ? 'Tip.tooltip.hover' : 'Tip.tooltip.press'),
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
                  di<Settings>().putBool(Settings.TIP_TOOLTIP_ON, false)),
        ),
      ],
    );
  }
}
