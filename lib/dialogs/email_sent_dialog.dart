import 'package:flutter/material.dart';
import 'package:app_core/app_core.dart';

/// Dialog shown after email has been sent (verification or password reset)
/// Redesigned for simpler UX without resend button
class EmailSentDialog extends StatelessWidget {
  final String email;
  final VoidCallback onChangeEmail;
  final String titleL10nKey;  // e.g., 'User.register.sent.title'

  const EmailSentDialog({
    super.key,
    required this.email,
    required this.onChangeEmail,
    required this.titleL10nKey,
  });

  String _getL10nKey(String suffix) {
    // Derive prefix from title key (e.g., 'User.register.sent.title' -> 'User.register.sent')
    final parts = titleL10nKey.split('.');
    if (parts.length >= 2) {
      parts.removeLast(); // Remove 'title'
      return '${parts.join('.')}.$suffix';
    }
    return suffix;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context);

    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.mark_email_read_rounded, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(l10n.t8(titleL10nKey))),  // "E-Mail gesendet"
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Email display
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.email_rounded, size: 20,
                      color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(email,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        )),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Instructions
            Text(_getL10nKey('instructions'),
                style: theme.textTheme.titleSmall),
            const SizedBox(height: 12),
            _InstructionStep(number: 1, text: l10n.t8(_getL10nKey('step1'))),
            _InstructionStep(number: 2, text: l10n.t8(_getL10nKey('step2'))),
            _InstructionStep(number: 3, text: l10n.t8(_getL10nKey('step3'))),
            const SizedBox(height: 16),
            // Wait notice
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.schedule_rounded, size: 20,
                      color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(l10n.t8(_getL10nKey('wait')),
                        style: theme.textTheme.bodySmall),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actionsAlignment: MainAxisAlignment.spaceBetween,
      actions: [
        TextButton(  // Change email (left)
          onPressed: onChangeEmail,
          child: Text(l10n.t8(_getL10nKey('changeEmail')).toUpperCase()),
        ),
        TextButton(  // OK button for dismissing (right) - TextButton, not FilledButton
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.t8('Button.ok').toUpperCase()),
        ),
        // NO RESEND BUTTON
      ],
    );
  }
}

class _InstructionStep extends StatelessWidget {
  final int number;
  final String text;

  const _InstructionStep({
    required this.number,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$number',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
