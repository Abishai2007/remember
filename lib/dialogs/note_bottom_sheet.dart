import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/models/models.dart';
import 'package:url_launcher/url_launcher.dart';

/// Bottom sheet for viewing and editing verse notes.
///
/// Displays note in formatted view mode with clickable links,
/// and switches to edit mode for modifications.
class NoteBottomSheet extends StatefulWidget {
  final Verse verse;

  const NoteBottomSheet({
    super.key,
    required this.verse,
  });

  @override
  State<NoteBottomSheet> createState() => _NoteBottomSheetState();
}

class _NoteBottomSheetState extends State<NoteBottomSheet> {
  late bool _isEditing;
  late TypographController _controller;
  final FocusNode _focusNode = FocusNode();
  Verse? _updatedVerse;

  @override
  void initState() {
    super.initState();
    // Start in edit mode if no note exists
    _isEditing = widget.verse.note == null || widget.verse.note!.isEmpty;
    _controller = TypographController(text: widget.verse.note ?? '');
    _updatedVerse = null;
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _save() {
    final noteText = _controller.text.trim();

    // Update the verse reference (needed for parent widget update)
    _updatedVerse = widget.verse.copyWith(
      note: noteText.isEmpty ? null : noteText,
      nullValues: noteText.isEmpty ? ['note'] : [],
    );

    // Switch to display mode instead of closing
    setState(() {
      _isEditing = false;
    });
  }

  void _switchToEdit() {
    setState(() {
      _isEditing = true;
    });
    // Focus the text field after switching to edit mode
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  void _cancelEdit() {
    // Reset controller to original note
    _controller.text = (_updatedVerse ?? widget.verse).note ?? '';
    setState(() {
      _isEditing = false;
    });
  }

  void _handleLinkTap(String url) async {
    try {
      String processedUrl = url.trim();

      // Security: Validate URL scheme before processing
      // First, try to parse the URL to check if it has a scheme
      final testUri = Uri.tryParse(processedUrl);
      if (testUri != null && testUri.hasScheme) {
        // URL already has a scheme - validate it's safe (http/https only)
        final scheme = testUri.scheme.toLowerCase();
        if (scheme != 'http' && scheme != 'https') {
          // Block dangerous schemes: javascript:, data:, vbscript:, file:, etc.
          if (mounted) {
            final t8 = L10n.of(context).t8;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(t8('Note.linkCannotOpen', [url]))),
            );
          }
          return;
        }
      } else {
        // No scheme detected - add https:// prefix
        if (!processedUrl.startsWith('http://') && !processedUrl.startsWith('https://')) {
          processedUrl = 'https://$processedUrl';
        }
      }

      final uri = Uri.parse(processedUrl);
      final canLaunch = await canLaunchUrl(uri);

      if (canLaunch) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          final t8 = L10n.of(context).t8;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(t8('Note.linkCannotOpen', [url]))),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        final t8 = L10n.of(context).t8;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t8('Note.linkCannotOpen', [url]))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t8 = L10n.of(context).t8;
    final theme = Theme.of(context);

    return DraggableScrollableSheet(
      initialChildSize: 0.5,
      minChildSize: 0.3,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerLow,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Column(
            children: [
              // Drag handle
              Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Header with title and close button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    // Title (left-aligned, takes remaining space)
                    Expanded(
                      child: Text(
                        t8('Note.title'),
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    // Close button - always dismisses the sheet
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.pop(context, _updatedVerse),
                      tooltip: t8('Button.close'),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              // Content area
              Expanded(
                child: _isEditing
                    ? _buildEditView(scrollController, theme, t8)
                    : _buildDisplayView(scrollController, theme, t8),
              ),
              // Bottom action bar
              SafeArea(
                top: false,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: theme.colorScheme.outlineVariant,
                        width: 1,
                      ),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Secondary action (left) - only visible in edit mode
                      if (_isEditing)
                        TextButton(
                          style: TextButton.styleFrom(
                            foregroundColor: theme.textTheme.bodySmall!.color,
                            padding: const EdgeInsets.all(16.0),
                          ),
                          onPressed: _cancelEdit,
                          child: Text(
                            t8('Button.cancel').toUpperCase(),
                          ),
                        )
                      else
                        const SizedBox.shrink(), // Empty space in view mode
                      // Primary action (right)
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                        ),
                        icon: Icon(_isEditing ? Icons.save_rounded : Icons.edit_rounded),
                        label: Text(_isEditing ? t8('Button.save').toUpperCase() : t8('Button.edit').toUpperCase()),
                        onPressed: _isEditing ? _save : _switchToEdit,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDisplayView(
    ScrollController scrollController,
    ThemeData theme,
    String Function(String) t8,
  ) {
    final note = (_updatedVerse ?? widget.verse).note;
    if (note == null || note.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.note_alt_outlined,
              size: 48,
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              t8('Note.empty'),
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      controller: scrollController,
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: double.infinity,
        child: Typogram(
          text: note,
          style: theme.textTheme.bodyLarge,
          onLinkTap: _handleLinkTap,
        ),
      ),
    );
  }

  Widget _buildEditView(
    ScrollController scrollController,
    ThemeData theme,
    String Function(String) t8,
  ) {
    return SingleChildScrollView(
      controller: scrollController,
      padding: const EdgeInsets.all(16),
      child: TextField(
        controller: _controller,
        focusNode: _focusNode,
        maxLines: null,
        minLines: 5,
        autofocus: widget.verse.note == null || widget.verse.note!.isEmpty,
        decoration: InputDecoration(
          hintText: t8('Note.hint'),
        ),
        style: theme.textTheme.bodyLarge,
        contextMenuBuilder: (context, editableTextState) {
          return _controller.buildContextMenu(context, editableTextState);
        },
      ),
    );
  }
}
