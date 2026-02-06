import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

class ConfirmDialog {
  final String titleL10nKey;
  final String confirmL10nKey;
  final String? summaryL10nKey;
  final Map<String, String>? replacements;
  final Color? confirmColor;
  final void Function()? onConfirm;

  const ConfirmDialog({
    required this.titleL10nKey,
    required this.confirmL10nKey,
    this.summaryL10nKey,
    this.replacements,
    this.confirmColor,
    this.onConfirm,
  });

  String _applyReplacements(String text) {
    if (replacements == null) return text;
    var result = text;
    for (final entry in replacements!.entries) {
      result = result.replaceAll('{${entry.key}}', entry.value);
    }
    return result;
  }

  Future<bool?> show(BuildContext ctx) {
    return showDialog<bool>(
        context: ctx,
        builder: (ctx) => AlertDialog(
                title: Text(_applyReplacements(L10n.of(ctx).t8(titleL10nKey))),
                content: SingleChildScrollView(
                    child: ListBody(
                  children: <Widget>[
                    Typogram(text: _applyReplacements(L10n.of(ctx)
                        .t8(summaryL10nKey ?? 'Dialog.confirm.summary'))),
                  ],
                )),
                actionsAlignment: MainAxisAlignment.spaceBetween,
                actions: <Widget>[
                  TextButton(
                      style: TextButton.styleFrom(
                          foregroundColor:
                              Theme.of(ctx).textTheme.bodySmall!.color,
                          padding: const EdgeInsets.all(16.0)),
                      onPressed: () {
                        Navigator.of(ctx).pop(false);
                      },
                      child:
                          Text(L10n.of(ctx).t8('Button.cancel').toUpperCase())),
                  TextButton(
                      style: confirmColor != null
                          ? TextButton.styleFrom(
                              foregroundColor: confirmColor,
                              padding: const EdgeInsets.all(16.0))
                          : TextButton.styleFrom(
                              padding: const EdgeInsets.all(16.0)),
                      onPressed: () {
                        onConfirm?.call();
                        Navigator.of(ctx).pop(true);
                      },
                      child:
                          Text(L10n.of(ctx).t8(confirmL10nKey).toUpperCase())),
                ]));
  }
}
