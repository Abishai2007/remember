import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/dialogs/confirm_dialog.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/theme.dart';
import 'package:url_launcher/url_launcher.dart';

/// Bottom sheet for viewing and editing verse notes.
///
/// Displays note in formatted view mode with clickable links,
/// and switches to edit mode for modifications.
class NoteBottomSheet extends StatefulWidget {
  final Verse verse;
  final void Function(Verse)? onSaved;

  const NoteBottomSheet({
    super.key,
    required this.verse,
    this.onSaved,
  });

  @override
  State<NoteBottomSheet> createState() => _NoteBottomSheetState();
}

class _NoteBottomSheetState extends State<NoteBottomSheet> {
  late bool _isEditing;
  late TypographController _controller;
  final _formKey = GlobalKey<FormState>();
  final FocusNode _focusNode = FocusNode();
  Verse? _updatedVerse;

  @override
  void initState() {
    super.initState();
    // Start in edit mode if no note exists
    _isEditing = widget.verse.note == null || widget.verse.note!.isEmpty;
    _controller =
        TypographController(text: widget.verse.note ?? '', linksIncluded: true);
    _updatedVerse = null;
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final noteText = _controller.text.trim();

    _updatedVerse = widget.verse.copyWith(
      note: noteText.isEmpty ? null : noteText,
      nullValues: noteText.isEmpty ? ['note'] : [],
    );

    I<VersesBloc>().add(EntitiesUpdated([_updatedVerse!], persist: true));
    widget.onSaved?.call(_updatedVerse!);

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

  void _delete() async {
    final confirmed = await ConfirmDialog(
      titleL10nKey: 'Note.delete',
      confirmL10nKey: 'Button.delete',
      confirmColor: Theme.of(context).colorScheme.error,
    ).show(context);
    if (confirmed != true || !mounted) return;

    _updatedVerse = widget.verse.copyWith(note: null, nullValues: ['note']);
    I<VersesBloc>().add(EntitiesUpdated([_updatedVerse!], persist: true));
    widget.onSaved?.call(_updatedVerse!);
    _controller.clear();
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
        processedUrl = 'https://$processedUrl';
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

    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: DraggableScrollableSheet(
        initialChildSize: 0.5,
        minChildSize: 0.3,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) {
          return Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerLow,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Column(
              children: [
                // Header with drag handle, title, and action buttons
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Column(
                    children: [
                      // Drag handle
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.onSurfaceVariant
                              .withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Title and action buttons
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          children: [
                            // Title (left-aligned, takes remaining space)
                            Expanded(
                              child: Text(
                                t8('Note.title'),
                                style: theme.textTheme.titleLarge,
                              ),
                            ),
                            // Action buttons (right-aligned)
                            if (_isEditing) ...[
                              // Save button (primary action - emphasized with filled style)
                              IconButton.filled(
                                style: AppTheme.filledIconButtonStyle,
                                icon: const Icon(Icons.save_rounded),
                                onPressed: _save,
                                tooltip: t8('Button.save'),
                              ),
                              // Spacing to prevent accidental taps
                              const SizedBox(width: 24),
                              // Cancel button (replaces close button in edit mode)
                              IconButton(
                                icon: const Icon(Icons.close_rounded),
                                onPressed: _cancelEdit,
                                tooltip: t8('Button.cancel'),
                              ),
                            ] else ...[
                              // Edit button in view mode
                              IconButton(
                                icon: const Icon(Icons.edit_rounded),
                                onPressed: _switchToEdit,
                                tooltip: t8('Button.edit'),
                              ),
                              // Delete button in view mode
                              IconButton(
                                icon: const Icon(Icons.delete_rounded),
                                onPressed: _delete,
                                tooltip: t8('Button.delete'),
                              ),
                              // Close button (dismissal action - separated)
                              IconButton(
                                icon: const Icon(Icons.close_rounded),
                                onPressed: () =>
                                    Navigator.pop(context, _updatedVerse),
                                tooltip: t8('Button.close'),
                              ),
                            ],
                          ],
                        ),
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
              ],
            ),
          );
        },
      ),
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
              Icons.sticky_note_2_outlined,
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
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        controller: scrollController,
        padding: const EdgeInsets.all(16),
        child: Typograph(
          l10nKey: 'Note.hint',
          controller: _controller,
          focusNode: _focusNode,
          maxLines: null,
          minLines: 5,
          autofocus: widget.verse.note == null || widget.verse.note!.isEmpty,
          validator: Validators.maxLength(context, 10000),
          autovalidateMode: AutovalidateMode.onUserInteraction,
          linksIncluded: true,
        ),
      ),
    );
  }
}
