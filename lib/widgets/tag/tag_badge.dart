import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:repository/repository.dart';

/// Badge widget that displays tag status in the tags list.
///
/// Shows different visual states based on tag type:
/// - Unpublished/local tag: Grey label icon
/// - Published tag: Primary colored public icon
/// - Subscribed tag: Tertiary colored bookmark icon
/// - Has updates: Notification dot overlay
class TagBadge extends StatelessWidget {
  final TagEntity tag;
  final bool hasUpdates;
  final VoidCallback onTap;

  const TagBadge({
    super.key,
    required this.tag,
    required this.hasUpdates,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 48,
      height: 48,
      child: Stack(
        children: [
          IconButton(
            icon: _getBadgeIcon(),
            iconSize: 24,
            onPressed: onTap,
            tooltip: _getTooltip(context),
            style: IconButton.styleFrom(
              backgroundColor: _getBackgroundColor(context),
              foregroundColor: _getIconColor(context),
            ),
          ),
          if (hasUpdates) _buildNotificationDot(context),
        ],
      ),
    );
  }

  Icon _getBadgeIcon() {
    if (tag.isFromSubscription) {
      return const Icon(Icons.bookmark_rounded);
    } else if (tag.published) {
      return const Icon(Icons.public_rounded);
    } else {
      return const Icon(Icons.label_outline);
    }
  }

  Color _getBackgroundColor(BuildContext context) {
    if (tag.isFromSubscription) {
      return Theme.of(context).colorScheme.tertiaryContainer;
    } else if (tag.published) {
      return Theme.of(context).colorScheme.primaryContainer;
    } else {
      return Theme.of(context).colorScheme.surfaceContainerHighest;
    }
  }

  Color _getIconColor(BuildContext context) {
    if (tag.isFromSubscription) {
      return Theme.of(context).colorScheme.tertiary;
    } else if (tag.published) {
      return Theme.of(context).colorScheme.primary;
    } else {
      return Theme.of(context)
          .colorScheme
          .onSurfaceVariant
          .withValues(alpha: 0.6);
    }
  }

  String _getTooltip(BuildContext context) {
    if (tag.isFromSubscription) {
      return hasUpdates
          ? L10n.of(context).t8('Tag.updateAvailable')
          : L10n.of(context).t8('Tag.subscribedCollection');
    } else if (tag.published) {
      return L10n.of(context).t8('Tag.publishedCollection');
    } else if (I<AuthBloc>().state is AccessRemote) {
      return L10n.of(context).t8('Tag.unpublishedLabel');
    } else {
      return L10n.of(context).t8('Tag.localLabel');
    }
  }

  Widget _buildNotificationDot(BuildContext context) {
    return Positioned(
      right: 6,
      top: 6,
      child: Container(
        width: 14,
        height: 14,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.secondary,
          shape: BoxShape.circle,
          border: Border.all(
            color: Theme.of(context).colorScheme.surface,
            width: 2.0,
          ),
        ),
      ),
    );
  }
}
