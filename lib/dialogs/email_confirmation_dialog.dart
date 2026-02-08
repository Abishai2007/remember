import 'package:flutter/material.dart';
import 'package:app_core/app_core.dart';

/// Dialog shown before sending email (verification or password reset)
/// Redesigned for simpler UX with questions format
class EmailConfirmationDialog extends StatelessWidget {
  final String email;
  final VoidCallback onBack;
  final VoidCallback onConfirm;
  final String titleL10nKey; // e.g., 'User.register.title'

  const EmailConfirmationDialog({
    super.key,
    required this.email,
    required this.onBack,
    required this.onConfirm,
    required this.titleL10nKey,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context);

    return AlertDialog(
      title: Text(l10n.t8(titleL10nKey)), // Reuse form title
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Email display (no summary text)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.email_rounded, size: 20,
                      color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      email,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Typogram(text: l10n.t8('User.email.confirm')),
          ],
        ),
      ),
      actionsAlignment: MainAxisAlignment.spaceBetween, // Spread buttons
      actions: [
        TextButton(
          style: TextButton.styleFrom(
              foregroundColor: theme.textTheme.bodySmall!.color,
              padding: const EdgeInsets.all(16.0)),
          onPressed: onBack,
          child: Text(l10n.t8('Button.back').toUpperCase()),
        ),
        TextButton(
          style: TextButton.styleFrom(
              padding: const EdgeInsets.all(16.0)),
          onPressed: onConfirm,
          child: Text(
              l10n.t8('Button.confirm').toUpperCase()),
        ),
      ],
    );
  }
}
