import 'package:flutter/material.dart';
import 'package:repository/repository.dart';

import 'confirm_dialog.dart';

/// Shows a confirmation dialog for deleting a tag.
///
/// Only used for regular (unpublished, non-subscription) tags.
/// Published tags must be unpublished first, subscription tags use
/// showUnsubscribeConfirmation instead.
///
/// Returns true if user confirms deletion, false or null otherwise.
Future<bool?> showTagDeleteConfirmation({
  required BuildContext context,
  required TagEntity tag,
  required int verseCount,
}) {
  return ConfirmDialog(
    titleL10nKey: 'Tag.deleteConfirmation',
    summaryL10nKey: 'Tag.deleteMessage',
    confirmL10nKey: 'Button.delete',
    replacements: {'name': tag.text, 'count': verseCount.toString()},
    confirmColor: Theme.of(context).colorScheme.error,
  ).show(context);
}

/// Shows a confirmation dialog for ending a subscription to a tag.
///
/// Returns true if user confirms ending subscription, false or null otherwise.
Future<bool?> showUnsubscribeConfirmation({
  required BuildContext context,
  required TagEntity tag,
  required int verseCount,
}) {
  return ConfirmDialog(
    titleL10nKey: 'Tag.endSubscriptionConfirmation',
    summaryL10nKey: 'Tag.endSubscriptionMessage',
    confirmL10nKey: 'Tag.endSubscription',
    replacements: {'name': tag.text, 'count': verseCount.toString()},
    confirmColor: Theme.of(context).colorScheme.primary,
  ).show(context);
}
