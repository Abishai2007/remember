import 'package:app_core/app_core.dart';
import 'package:collection/collection.dart';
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

  /// Optional helper text displayed below the first dropdown in form mode.
  final String? helperText;

  /// Optional error text displayed instead of [helperText] when set.
  final String? errorText;

  const LanguageSelectionRow({
    super.key,
    required this.language,
    required this.langRef,
    required this.onLanguageChanged,
    required this.onLangRefChanged,
    this.dense = false,
    this.helperText,
    this.errorText,
  });

  /// Build reference language map, ensuring current value is included
  Map<String, String> _buildLangRefItems(BuildContext context) {
    final items = langRefMap(context, includingCurrentLocales: true);
    if (items.containsKey(langRef)) return items;   // RETURN
    final all = Map<String, String>.from(items);
    all[langRef] = localeNameOf(context, langRef);
    return Map.fromEntries(all.entries.sorted((a, b) => TextUtil.compareDiacriticInsensitive(a.value, b.value)));
  }

  /// Build Bible language map, ensuring current value is included
  Map<String, String> _buildLanguageItems(BuildContext context) {
    final items = languageMap(context, includingCurrentLocales: true);
    if (items.containsKey(language)) return items;   // RETURN
    final all = Map<String, String>.from(items);
    all[language] = localeNameOf(context, language);
    final ot = all.remove('ot');
    final sorted = Map.fromEntries(all.entries.sorted((a, b) => TextUtil.compareDiacriticInsensitive(a.value, b.value)));
    if (ot != null) sorted['ot'] = ot;
    return sorted;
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                key: ValueKey('langRef_$langRef'),
                decoration: DefaultInputDecoration(
                  iconData: Icons.language_rounded,
                  labelText: t8('Verse.references'),
                ),
                initialValue: langRef,
                isExpanded: true,
                items: _buildLangRefItems(context)
                    .entries
                    .map((e) => DropdownMenuItem(
                        value: e.key,
                        child:
                            Text(e.value, overflow: TextOverflow.ellipsis)))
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
                ),
                initialValue: language,
                isExpanded: true,
                items: _buildLanguageItems(context)
                    .entries
                    .map((e) => DropdownMenuItem(
                        value: e.key,
                        child:
                            Text(e.value, overflow: TextOverflow.ellipsis)))
                    .toList(),
                onChanged: (value) => onLanguageChanged(value!),
              ),
            ),
          ],
        ),
        if (errorText != null && errorText!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(left: 12, top: 4),
            child: Text(
              errorText!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
            ),
          )
        else if (helperText != null && helperText!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(left: 12, top: 4),
            child: Text(
              helperText!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).hintColor,
                  ),
            ),
          ),
      ],
    );
  }
}
