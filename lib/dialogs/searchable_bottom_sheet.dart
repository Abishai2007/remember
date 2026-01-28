import 'package:flutter/material.dart';

/// Reusable bottom sheet with search functionality.
///
/// Provides a consistent structure for bottom sheets that need:
/// - Drag handle for dismissal
/// - Title with close button
/// - Search text field
/// - Optional header content (e.g., dropdowns)
/// - Scrollable content area
class SearchableBottomSheet extends StatelessWidget {
  /// Title displayed at the top of the sheet.
  final String title;

  /// Hint text for the search field.
  final String searchHint;

  /// Message shown when content is empty.
  final String emptyMessage;

  /// Optional widget displayed between search field and content.
  /// Use for additional controls like language dropdowns.
  final Widget? headerContent;

  /// Builder for the main content area.
  /// Receives the scroll controller required by DraggableScrollableSheet.
  final Widget Function(ScrollController scrollController) listBuilder;

  /// Callback when search text changes.
  final void Function(String)? onSearchChanged;

  /// Whether content is currently loading.
  final bool isLoading;

  /// Whether the content list is empty (after filtering).
  final bool isEmpty;

  /// Initial height as fraction of screen (0.0 to 1.0).
  final double initialChildSize;

  /// Minimum height as fraction of screen.
  final double minChildSize;

  /// Maximum height as fraction of screen.
  final double maxChildSize;

  const SearchableBottomSheet({
    super.key,
    required this.title,
    required this.searchHint,
    required this.emptyMessage,
    this.headerContent,
    required this.listBuilder,
    this.onSearchChanged,
    this.isLoading = false,
    this.isEmpty = false,
    this.initialChildSize = 0.7,
    this.minChildSize = 0.5,
    this.maxChildSize = 0.9,
  });

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: initialChildSize,
      minChildSize: minChildSize,
      maxChildSize: maxChildSize,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Header with drag handle
              _buildHeader(context),
              const Divider(height: 1),

              // Optional header content (e.g., language selectors)
              if (headerContent != null) headerContent!,

              // Search field
              _buildSearchField(context),

              // Content area
              Expanded(
                child: _buildContent(context, scrollController),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        children: [
          // Drag handle
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 12),
          // Title and close button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: TextField(
        decoration: InputDecoration(
          hintText: searchHint,
          prefixIcon: const Icon(Icons.search),
          isDense: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          filled: true,
        ),
        onChanged: onSearchChanged,
      ),
    );
  }

  Widget _buildContent(BuildContext context, ScrollController scrollController) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (isEmpty) {
      return Center(
        child: Text(
          emptyMessage,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: Colors.grey,
          ),
        ),
      );
    }

    return listBuilder(scrollController);
  }
}
