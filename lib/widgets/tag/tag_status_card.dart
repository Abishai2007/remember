import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:repository/repository.dart';

/// Status card that displays contextual actions for tag management.
///
/// Adapts its content based on tag type:
/// - Unpublished: Publish action
/// - Published: Management actions (Update, Share, Metrics, Unpublish)
/// - Subscribed (up-to-date): Check and View actions
/// - Subscribed (updates available): Sync action + secondary actions
class TagStatusCard extends StatelessWidget {
  final TagEntity tag;
  final bool hasUpdates;
  final VoidCallback? onPublish;
  final VoidCallback? onUpdate;
  final VoidCallback? onShare;
  final VoidCallback? onMetrics;
  final VoidCallback? onUnpublish;
  final VoidCallback? onCheck;
  final VoidCallback? onSync;
  final VoidCallback? onViewSource;
  final VoidCallback? onDismiss;

  const TagStatusCard({
    super.key,
    required this.tag,
    this.hasUpdates = false,
    this.onPublish,
    this.onUpdate,
    this.onShare,
    this.onMetrics,
    this.onUnpublish,
    this.onCheck,
    this.onSync,
    this.onViewSource,
    this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).dividerColor,
          width: 1,
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: _buildCardContent(context),
    );
  }

  Widget _buildCardContent(BuildContext context) {
    if (tag.isFromSubscription) {
      return hasUpdates
          ? _buildSubscribedWithUpdatesCard(context)
          : _buildSubscribedUpToDateCard(context);
    } else if (tag.published) {
      return _buildPublishedCard(context);
    } else {
      return _buildUnpublishedCard(context);
    }
  }

  // Unpublished Tag Card
  Widget _buildUnpublishedCard(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Icon(
              Icons.upload_rounded,
              size: 20,
              color: Theme.of(context).colorScheme.secondary,
            ),
            const SizedBox(width: 8),
            Text(
              L10n.of(context).t8('Tag.readyToShare'),
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          L10n.of(context).t8('Tag.shareDescription'),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 48),
            backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
            foregroundColor: Theme.of(context).colorScheme.onSecondaryContainer,
          ),
          onPressed: onPublish,
          child: Text(L10n.of(context).t8('Tag.publishCollection')),
        ),
      ],
    );
  }

  // Published Tag Card
  Widget _buildPublishedCard(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Icon(
              Icons.public_rounded,
              size: 20,
              color: Theme.of(context).colorScheme.secondary,
            ),
            const SizedBox(width: 8),
            Text(
              L10n.of(context).t8('Tag.managePublished'),
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 44),
                ),
                onPressed: onUpdate,
                child: Text(
                  L10n.of(context).t8('Tag.updateDeck'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 44),
                ),
                onPressed: onShare,
                child: Text(
                  L10n.of(context).t8('Tag.shareLink'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 44),
                ),
                onPressed: onMetrics,
                child: Text(
                  L10n.of(context).t8('Tag.viewMetrics'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextButton(
          style: TextButton.styleFrom(
            minimumSize: const Size(double.infinity, 44),
            foregroundColor: Theme.of(context).colorScheme.error,
          ),
          onPressed: onUnpublish,
          child: Text(L10n.of(context).t8('Tag.unpublishCollection')),
        ),
      ],
    );
  }

  // Subscribed Tag Card - Up to Date
  Widget _buildSubscribedUpToDateCard(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Icon(
              Icons.bookmark_rounded,
              size: 20,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 8),
            Text(
              L10n.of(context).t8('Tag.subscriptionStatus'),
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Text(
              '${L10n.of(context).t8('Tag.lastSynced')}: ',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            Text(
              _getLastSyncedText(context),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.check_circle_rounded,
              size: 16,
              color: Theme.of(context).colorScheme.secondary,
            ),
            const SizedBox(width: 4),
            Text(
              L10n.of(context).t8('Tag.upToDate'),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.secondary,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 44),
                ),
                onPressed: onCheck,
                child: Text(
                  L10n.of(context).t8('Tag.checkForUpdates'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 44),
                ),
                onPressed: onViewSource,
                child: Text(
                  L10n.of(context).t8('Tag.viewSource'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Subscribed Tag Card - Updates Available
  Widget _buildSubscribedWithUpdatesCard(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              size: 20,
              color: Theme.of(context).colorScheme.tertiary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                L10n.of(context).t8('Tag.updateAvailable'),
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          L10n.of(context).t8('Tag.publisherUpdated'),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 4),
        Text(
          '${L10n.of(context).t8('Tag.lastSynced')}: ${_getLastSyncedText(context)}',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 52),
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Theme.of(context).colorScheme.onPrimary,
          ),
          icon: const Icon(Icons.sync_rounded),
          onPressed: onSync,
          label: Text(L10n.of(context).t8('Tag.syncNow')),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 44),
                ),
                onPressed: onViewSource,
                child: Text(
                  L10n.of(context).t8('Tag.viewSource'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 44),
                ),
                onPressed: onDismiss,
                child: Text(
                  L10n.of(context).t8('Tag.dismiss'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _getLastSyncedText(BuildContext context) {
    if (tag.originRefreshed == null) {
      return L10n.of(context).t8('Tag.never');
    }

    final lastSynced = DateTime.fromMillisecondsSinceEpoch(tag.originRefreshed!);
    final now = DateTime.now();
    final difference = now.difference(lastSynced);

    if (difference.inDays > 0) {
      return '${difference.inDays} ${L10n.of(context).t8('Tag.daysAgo')}';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} ${L10n.of(context).t8('Tag.hoursAgo')}';
    } else {
      return L10n.of(context).t8('Tag.justNow');
    }
  }
}
