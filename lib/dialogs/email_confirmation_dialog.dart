import 'package:flutter/material.dart';
import 'package:app_core/app_core.dart';

/// Dialog shown before sending email (verification or password reset)
/// Redesigned for simpler UX with questions format
class EmailConfirmationDialog extends StatelessWidget {
  final String email;
  final VoidCallback onEditEmail;
  final VoidCallback onSend;
  final String titleL10nKey;      // e.g., 'User.register.title'
  final String sendButtonL10nKey; // e.g., 'User.register.submit'

  const EmailConfirmationDialog({
    super.key,
    required this.email,
    required this.onEditEmail,
    required this.onSend,
    required this.titleL10nKey,
    required this.sendButtonL10nKey,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context);

    return AlertDialog(
      title: Text(l10n.t8(titleL10nKey)),  // Reuse form title
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Email display (no summary text)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.email_rounded, color: theme.colorScheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      email,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Questions (no header, just bullets with em-dash)
            _QuestionBullet(
              text: l10n.t8('User.register.confirm.emailCorrect'),
            ),
            _QuestionBullet(
              text: l10n.t8('User.register.confirm.inboxSpace'),
            ),
          ],
        ),
      ),
      actionsAlignment: MainAxisAlignment.spaceBetween,  // Spread buttons
      actions: [
        TextButton(
          onPressed: onEditEmail,
          child: Text(l10n.t8('User.register.confirm.editEmail').toUpperCase()),
        ),
        TextButton(  // Use TextButton instead of FilledButton
          onPressed: onSend,
          child: Text(l10n.t8(sendButtonL10nKey).toUpperCase()),  // e.g., "REGISTRIEREN"
        ),
      ],
    );
  }
}

class _QuestionBullet extends StatelessWidget {
  final String text;

  const _QuestionBullet({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('– ', style: TextStyle(fontSize: 16, height: 1.5)),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}
