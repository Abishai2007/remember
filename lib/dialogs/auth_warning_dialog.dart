import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

/// Informational dialog shown when authentication is suspended due to persistent auth failures.
///
/// Displays instructions for backing up verses before access is lost.
/// User can dismiss by tapping outside the dialog.
class AuthWarningDialog {
  final String message;

  const AuthWarningDialog({required this.message});

  Future<void> show(BuildContext ctx) {
    return showDialog<void>(
      context: ctx,
      barrierDismissible: true,
      builder: (ctx) => AlertDialog(
        title: Text(L10n.of(ctx).t8('Dialog.authWarning.title')),
        content: SingleChildScrollView(
          child: ListBody(
            children: <Widget>[
              Text(message),
              const SizedBox(height: 16),
              Text(
                L10n.of(ctx).t8('Dialog.authWarning.summary'),
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              _buildExportInstructions(ctx),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExportInstructions(BuildContext ctx) {
    final textStyle = Theme.of(ctx).textTheme.bodySmall;
    final l10n = L10n.of(ctx);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.t8('Dialog.authWarning.exportInstructions.title'),
          style: textStyle?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        _buildStep(1, l10n.t8('Dialog.authWarning.exportInstructions.step1'), textStyle),
        _buildStep(2, l10n.t8('Dialog.authWarning.exportInstructions.step2'), textStyle),
        _buildStep(3, l10n.t8('Dialog.authWarning.exportInstructions.step3'), textStyle),
        _buildStep(4, l10n.t8('Dialog.authWarning.exportInstructions.step4'), textStyle),
        _buildStep(5, l10n.t8('Dialog.authWarning.exportInstructions.step5'), textStyle),
        const SizedBox(height: 8),
        Text(
          l10n.t8('Dialog.authWarning.exportInstructions.repeatForAccounts'),
          style: textStyle?.copyWith(fontStyle: FontStyle.italic),
        ),
      ],
    );
  }

  Widget _buildStep(int number, String text, TextStyle? style) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 4),
      child: Text('$number. $text', style: style),
    );
  }
}
