import 'package:flutter/material.dart';
import 'package:app_core/app_core.dart';
import 'package:remem_me/models/box.dart';
import 'package:repository/repository.dart';

import '../theme.dart';

class BoxOrderDialog extends StatelessWidget {
  const BoxOrderDialog({
    super.key,
    required this.tab, this.prevOrder,
  });

  final VerseBox tab;
  final VerseOrder? prevOrder;

  static const _options = [
    ('ALPHABET', 'VerseOrder.alphabet'),
    ('CANON', 'VerseOrder.canon'),
    ('TOPIC', 'VerseOrder.topic'),
    ('DATE', 'VerseOrder.date'),
    ('LEVEL', 'VerseOrder.level'),
    ('RANDOM', 'VerseOrder.random'),
  ];

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.current(context),
      child: SimpleDialog(
        title: Text(L10n.of(context).t8('VerseOrder.title')),
        children: [
          RadioGroup<String>(
            groupValue: prevOrder?.base ?? '',
            onChanged: (base) { if (base != null) _onTap(context, base); },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: _options
                  .where((o) => o.$1 != 'LEVEL' || tab != VerseBox.NEW)
                  .map((o) => _option(context, o.$1, o.$2))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _option(BuildContext ctx, String base, String l10nKey) {
    final isSelected = prevOrder?.base == base;

    return ListTile(
      leading: Radio<String>(value: base),
      title: Text(L10n.of(ctx).t8(l10nKey)),
      trailing: isSelected && base != 'RANDOM'
          ? Icon(
              prevOrder!.isAscending
                  ? Icons.arrow_upward
                  : Icons.arrow_downward,
              size: 20,
            )
          : null,
      onTap: () => _onTap(ctx, base),
    );
  }

  void _onTap(BuildContext ctx, String base) {
    final VerseOrder result;
    if (prevOrder != null && prevOrder!.base == base) {
      result = prevOrder!.toggled;
    } else if (base == 'DATE' && tab == VerseBox.NEW) {
      result = VerseOrder.DATE_DESC;
    } else {
      result = VerseOrderX.defaultFor(base);
    }
    Navigator.pop(ctx, result);
  }
}
