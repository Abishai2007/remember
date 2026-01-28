import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../../util/build_context.dart';

/// Reusable row with language and langRef dropdowns.
///
/// Used in:
/// - [EditAccountScreen] for account language settings (deferred save)
/// - [BibleVersionBottomSheet] for Bible language selection (immediate save)
class LanguageSelectionRow extends StatelessWidget {
  /// Current Bible/passage language code (e.g., 'en', 'es_ES')
  final String language;

  /// Current reference language code (e.g., 'en', 'es_ES')
  final String langRef;

  /// Called when the Bible/passage language changes
  final void Function(String) onLanguageChanged;

  /// Called when the reference language changes
  final void Function(String) onLangRefChanged;

  /// When true, uses compact styling for bottom sheets.
  /// When false, uses full form styling with labels and helper text.
  final bool dense;

  const LanguageSelectionRow({
    super.key,
    required this.language,
    required this.langRef,
    required this.onLanguageChanged,
    required this.onLangRefChanged,
    this.dense = false,
  });

  /// Build reference language map, ensuring current value is included
  Map<String, String> _buildLangRefItems(BuildContext context) {
    final items = Map<String, String>.from(langRefMap(context));
    if (!items.containsKey(langRef)) {
      items[langRef] = localeNameOf(context, langRef);
    }
    return items;
  }

  /// Build Bible language map, ensuring current value is included
  Map<String, String> _buildLanguageItems(BuildContext context) {
    final items = Map<String, String>.from(languageMap(context));
    if (!items.containsKey(language)) {
      items[language] = localeNameOf(context, language);
    }
    return items;
  }

  @override
  Widget build(BuildContext context) {
    return dense ? _buildDenseRow(context) : _buildFormRow(context);
  }

  /// Compact styling for bottom sheets
  Widget _buildDenseRow(BuildContext context) {
    final t8 = L10n.of(context).t8;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: DropdownButtonFormField<String>(
              key: ValueKey('langRef_$langRef'),
              decoration: InputDecoration(
                labelText: t8('Verse.references'),
                isDense: true,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              initialValue: langRef,
              isExpanded: true,
              items: _buildLangRefItems(context)
                  .entries
                  .map((e) => DropdownMenuItem(
                      value: e.key,
                      child: Text(e.value, overflow: TextOverflow.ellipsis)))
                  .toList(),
              onChanged: (value) => onLangRefChanged(value!),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: DropdownButtonFormField<String>(
              key: ValueKey('language_$language'),
              decoration: InputDecoration(
                labelText: t8('Verse.passages'),
                isDense: true,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              initialValue: language,
              isExpanded: true,
              items: _buildLanguageItems(context)
                  .entries
                  .map((e) => DropdownMenuItem(
                      value: e.key,
                      child: Text(e.value, overflow: TextOverflow.ellipsis)))
                  .toList(),
              onChanged: (value) => onLanguageChanged(value!),
            ),
          ),
        ],
      ),
    );
  }

  /// Full form styling — icon on first field only for width
  Widget _buildFormRow(BuildContext context) {
    final t8 = L10n.of(context).t8;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: DropdownButtonFormField<String>(
            key: ValueKey('langRef_$langRef'),
            decoration: DefaultInputDecoration(
              iconData: Icons.language_rounded,
              labelText: t8('Verse.references'),
              helperText: '',
            ),
            initialValue: langRef,
            isExpanded: true,
            items: _buildLangRefItems(context)
                .entries
                .map((e) => DropdownMenuItem(
                    value: e.key,
                    child: Text(e.value, overflow: TextOverflow.ellipsis)))
                .toList(),
            onChanged: (value) => onLangRefChanged(value!),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: DropdownButtonFormField<String>(
            key: ValueKey('language_$language'),
            decoration: DefaultInputDecoration(
              labelText: t8('Verse.passages'),
              helperText: '',
            ),
            initialValue: language,
            isExpanded: true,
            items: _buildLanguageItems(context)
                .entries
                .map((e) => DropdownMenuItem(
                    value: e.key,
                    child: Text(e.value, overflow: TextOverflow.ellipsis)))
                .toList(),
            onChanged: (value) => onLanguageChanged(value!),
          ),
        ),
      ],
    );
  }
}
