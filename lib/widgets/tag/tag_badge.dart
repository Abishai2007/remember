import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:repository/repository.dart';

/// Badge widget that displays tag status in the tags list.
///
/// Shows different visual states based on tag type and authentication:
/// - AccessLocal: No badge (empty space)
/// - Unpublished tag: Grey draft icon
/// - Published tag: Amber/success colored icon
/// - Subscribed tag: Red/primary colored icon
/// - Has updates: Primary color + blue notification dot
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
    final authState = I<AuthBloc>().state;

    // No badges in local-only mode
    if (authState is! AccessRemote) {
      return const SizedBox(width: 48);
    }

    return SizedBox(
      width: 56,
      height: 56,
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
      return const Icon(Icons.edit_note_rounded);
    }
  }

  Color _getBackgroundColor(BuildContext context) {
    if (tag.isFromSubscription) {
      return Theme.of(context).colorScheme.primaryContainer;
    } else if (tag.published) {
      return Theme.of(context).colorScheme.secondaryContainer;
    } else {
      return Theme.of(context).colorScheme.surfaceContainerHighest;
    }
  }

  Color _getIconColor(BuildContext context) {
    if (tag.isFromSubscription) {
      return Theme.of(context).colorScheme.primary;
    } else if (tag.published) {
      return Theme.of(context).colorScheme.secondary;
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
    } else {
      return L10n.of(context).t8('Tag.unpublishedLabel');
    }
  }

  Widget _buildNotificationDot(BuildContext context) {
    return Positioned(
      right: 8,
      top: 8,
      child: Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.tertiary,
          shape: BoxShape.circle,
          border: Border.all(
            color: Theme.of(context).colorScheme.surface,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
