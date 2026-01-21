import 'package:flutter/material.dart';
import 'package:app_core/app_core.dart';

/// Dialog shown before sending verification email to confirm:
/// 1. Email address is correct
/// 2. Inbox has available storage
class EmailConfirmationDialog extends StatefulWidget {
  final String email;
  final VoidCallback onEditEmail;
  final VoidCallback onSendVerification;

  const EmailConfirmationDialog({
    super.key,
    required this.email,
    required this.onEditEmail,
    required this.onSendVerification,
  });

  @override
  State<EmailConfirmationDialog> createState() =>
      _EmailConfirmationDialogState();
}

class _EmailConfirmationDialogState extends State<EmailConfirmationDialog> {
  bool _emailCorrect = false;
  bool _inboxHasSpace = false;

  bool get _canProceed => _emailCorrect && _inboxHasSpace;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context);

    return AlertDialog(
      title: Text(l10n.t8('User.register.confirm.title')),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.t8('User.register.confirm.summary')),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.email_rounded,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.email,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              l10n.t8('User.register.confirm.check'),
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 12),
            CheckboxListTile(
              value: _emailCorrect,
              onChanged: (value) {
                setState(() {
                  _emailCorrect = value ?? false;
                });
              },
              title: Text(l10n.t8('User.register.confirm.emailCorrect')),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
            ),
            CheckboxListTile(
              value: _inboxHasSpace,
              onChanged: (value) {
                setState(() {
                  _inboxHasSpace = value ?? false;
                });
              },
              title: Text(l10n.t8('User.register.confirm.inboxSpace')),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: widget.onEditEmail,
          child: Text(l10n.t8('User.register.confirm.editEmail').toUpperCase()),
        ),
        FilledButton(
          onPressed: _canProceed ? widget.onSendVerification : null,
          child: Text(l10n.t8('User.register.confirm.send').toUpperCase()),
        ),
      ],
    );
  }
}
