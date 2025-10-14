import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:repository/repository.dart';

/// Shows a confirmation dialog for deleting a tag.
///
/// The dialog message adapts based on tag state:
/// - Regular tags: Shows verse count
/// - Published tags: Warns about unpublishing
/// - Subscribed tags: Notifies about unsubscription
///
/// Returns true if user confirms deletion, false or null otherwise.
Future<bool?> showTagDeleteConfirmation({
  required BuildContext context,
  required TagEntity tag,
  required int verseCount,
  String? publisherName,
  int? subscriberCount,
}) {
  final l10n = L10n.of(context);

  // Build dynamic message
  String message = l10n.t8('Tag.deleteMessage').replaceAll('{count}', verseCount.toString());

  if (tag.published && subscriberCount != null && subscriberCount > 0) {
    message += '\n\n${l10n.t8('Tag.deleteUnpublishWarning')}';
  }

  if (tag.isFromSubscription && publisherName != null) {
    message += '\n\n${l10n.t8('Tag.deleteUnsubscribeNotice').replaceAll('{publisher}', publisherName)}';
  }

  return showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.t8('Tag.deleteConfirmation').replaceAll('{name}', tag.text)),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(l10n.t8('Button.cancel')),
        ),
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(ctx).colorScheme.error,
          ),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(l10n.t8('Button.delete')),
        ),
      ],
    ),
  );
}
