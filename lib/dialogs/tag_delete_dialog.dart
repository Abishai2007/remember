import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:repository/repository.dart';

/// Shows a confirmation dialog for deleting a tag.
///
/// The dialog message adapts based on tag state:
/// - Regular tags: Shows verse count and clarifies verses won't be deleted
/// - Published tags: Warns about subscription loss
///
/// Returns true if user confirms deletion, false or null otherwise.
Future<bool?> showTagDeleteConfirmation({
  required BuildContext context,
  required TagEntity tag,
  required int verseCount,
}) {
  final l10n = L10n.of(context);

  // Build dynamic message
  String message = l10n.t8('Tag.deleteMessage').replaceAll('{count}', verseCount.toString());

  if (tag.published) {
    message += '\n\n${l10n.t8('Tag.deleteUnpublishWarning')}';
  } else if (tag.isFromSubscription) {
    message += '\n\n${l10n.t8('Tag.deleteSubscriptionWarning')}';
  }

  return showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.t8('Tag.deleteConfirmation').replaceAll('{name}', tag.text)),
      content: Text(message),
      actionsAlignment: MainAxisAlignment.spaceBetween,
      actions: [
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(ctx).textTheme.bodySmall!.color,
          ),
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(l10n.t8('Button.cancel').toUpperCase()),
        ),
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(ctx).colorScheme.error,
          ),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(l10n.t8('Button.delete').toUpperCase()),
        ),
      ],
    ),
  );
}
