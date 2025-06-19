import 'package:flutter/material.dart';
import 'package:app_core/app_core.dart';

import '../loading_indicator.dart';
import 'score_info_footer.dart';

/// A base widget for displaying score data in a card.
/// This extracts common functionality between TotalScores and HighScores.
class BaseScoreCard extends StatelessWidget {
  /// The title or subtitle to display in the header.
  final String subtitle;

  /// The content to display in the card body.
  final Widget? contentBuilder;

  /// Whether to show the divider after the header in single column mode.
  final bool showDividerInSingleColumn;

  /// Builder for empty state when there's no data.
  final Widget? emptyStateBuilder;

  /// Optional header widget to display above the content.
  final Widget? headerWidget;

  /// Whether the card is in loading state.
  final bool isLoading;

  /// Whether to show the ScoreInfoFooter.
  final bool showFooter;

  const BaseScoreCard({
    super.key,
    required this.subtitle,
    this.contentBuilder,
    this.showDividerInSingleColumn = true,
    this.emptyStateBuilder,
    this.headerWidget,
    this.isLoading = false,
    this.showFooter = true,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const LoadingIndicator();
    }

    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: _buildCardContent(context),
    );
  }

  Widget _buildCardContent(BuildContext context) {
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenHeight < 640; // Threshold for "small" screens
    final theme = Theme.of(context);

    // Use 2 columns only on small screens in landscape mode
    final crossAxisCount = (isLandscape && isSmallScreen) ? 2 : 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header section
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (headerWidget != null)
                headerWidget!,
              Text(
                subtitle,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),

        // Optional divider in single column mode
        if (crossAxisCount == 1 && showDividerInSingleColumn) ...[
          const SizedBox(height: 6),
          const Divider(thickness: 0.5, height: 0, indent: 16, endIndent: 16)
        ],

        // Content area
        Expanded(
          child: contentBuilder == null
              ? _buildDefaultEmptyState(context)
              : contentBuilder!,
        ),

        // Footer
        if (showFooter)
          const ScoreInfoFooter(),
      ],
    );
  }

  /// Builds the default empty state widget.
  Widget _buildDefaultEmptyState(BuildContext context) {
    return emptyStateBuilder ?? Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.analytics_outlined,
            size: 48,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 16),
          Text(
            L10n.of(context).t8('Scores.no_data'),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// Helper method to calculate the crossAxisCount based on device orientation and screen size.
  /// This can be used in GridView builders that need responsive layout.
  static int calculateCrossAxisCount(BuildContext context) {
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenHeight < 640; // Threshold for "small" screens

    // Use 2 columns only on small screens in landscape mode
    return (isLandscape && isSmallScreen) ? 2 : 1;
  }
}
