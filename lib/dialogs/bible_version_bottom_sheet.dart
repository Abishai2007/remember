import 'package:app_core/app_core.dart';
import 'package:diacritic/diacritic.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/models/bibles/bibles.dart';
import 'package:remem_me/services/bible_service.dart';
import 'package:remem_me/dialogs/searchable_bottom_sheet.dart';
import 'package:remem_me/widgets/form/language_selection_row.dart';

/// Bottom sheet for selecting Bible versions with language configuration.
///
/// Displays:
/// - Reference language selector
/// - Bible language selector
/// - Searchable list of Bible translations
class BibleVersionBottomSheet extends StatefulWidget {
  final Locale initialLanguage;
  final Locale initialLangRef;
  final String? initialVersion;
  final void Function(String version) onVersionSelected;
  final void Function(Locale language, Locale langRef) onLanguagesChanged;

  const BibleVersionBottomSheet({
    super.key,
    required this.initialLanguage,
    required this.initialLangRef,
    this.initialVersion,
    required this.onVersionSelected,
    required this.onLanguagesChanged,
  });

  @override
  State<BibleVersionBottomSheet> createState() => _BibleVersionBottomSheetState();
}

class _BibleVersionBottomSheetState extends State<BibleVersionBottomSheet> {
  late String _language;
  late String _langRef;
  String? _selectedVersion;
  String _searchQuery = '';
  bool _isLoading = false;
  bool _hasScrolledToSelected = false;
  ScrollController? _scrollController;

  @override
  void initState() {
    super.initState();
    _language = widget.initialLanguage.toString();
    _langRef = widget.initialLangRef.toString();
    _selectedVersion = widget.initialVersion;
  }


  List<MapEntry<String, BibleVersion>> get _filteredVersions {
    final versions = I<BibleService>().versions;
    if (versions == null) return [];

    var entries = versions.entries.toList()
      ..sort((a, b) => removeDiacritics(a.value.name).compareTo(removeDiacritics(b.value.name)));

    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      entries = entries.where((e) =>
        e.value.name.toLowerCase().contains(query) ||
        e.key.toLowerCase().contains(query)
      ).toList();
    }
    return entries;
  }

  void _scrollToSelected() {
    if (_hasScrolledToSelected || _selectedVersion == null) return;
    _hasScrolledToSelected = true;

    final versions = _filteredVersions;
    final index = versions.indexWhere((e) => e.key == _selectedVersion);
    if (index > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController?.hasClients == true) {
          // Approximate item height ~72px (two-line ListTile)
          _scrollController!.animateTo(
            index * 72.0,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  Future<void> _onBibleLanguageChanged(String newLanguage) async {
    if (newLanguage == _language) return;

    setState(() {
      _language = newLanguage;
      _isLoading = true;
    });

    // Reload Bible versions for new language
    await I<BibleService>().init(TextUtil.toLocale(newLanguage), checksApi: false);

    if (!mounted) return;

    setState(() {
      _isLoading = false;
      _hasScrolledToSelected = false;
    });

    // Auto-save language changes to account
    widget.onLanguagesChanged(
      TextUtil.toLocale(_language),
      TextUtil.toLocale(_langRef),
    );
  }

  void _onRefLanguageChanged(String newLangRef) {
    if (newLangRef == _langRef) return;
    setState(() => _langRef = newLangRef);

    // Auto-save language changes to account
    widget.onLanguagesChanged(
      TextUtil.toLocale(_language),
      TextUtil.toLocale(_langRef),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t8 = L10n.of(context).t8;
    final filteredVersions = _filteredVersions;

    // Scroll to selected item on first build when versions are available
    if (filteredVersions.isNotEmpty && !_hasScrolledToSelected && _selectedVersion != null) {
      _scrollToSelected();
    }

    return SearchableBottomSheet(
      title: t8('Bible.select'),
      searchHint: t8('Button.search'),
      emptyMessage: t8('Setting.speech.voice.noResults'),
      isLoading: _isLoading,
      isEmpty: filteredVersions.isEmpty,
      headerContent: LanguageSelectionRow(
        language: _language,
        langRef: _langRef,
        onLanguageChanged: _onBibleLanguageChanged,
        onLangRefChanged: _onRefLanguageChanged,
        dense: true,
      ),
      onSearchChanged: (value) => setState(() {
        _searchQuery = value;
        _hasScrolledToSelected = false; // Allow re-scroll after search clear
      }),
      listBuilder: (scrollController) {
        _scrollController = scrollController;
        return ListView.builder(
          controller: scrollController,
          itemCount: filteredVersions.length,
          itemBuilder: (context, index) {
            final entry = filteredVersions[index];
            final isSelected = entry.key == _selectedVersion;
            return ListTile(
              title: Text(entry.value.name),
              subtitle: Text(entry.key,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  )),
              trailing: isSelected ? const Icon(Icons.check) : null,
              selected: isSelected,
              onTap: () {
                widget.onVersionSelected(entry.key);
                Navigator.pop(context);
              },
            );
          },
        );
      },
    );
  }

}

/// Show Bible version selector bottom sheet
Future<void> showBibleVersionBottomSheet({
  required BuildContext context,
  required Locale initialLanguage,
  required Locale initialLangRef,
  String? initialVersion,
  required void Function(String version) onVersionSelected,
  required void Function(Locale language, Locale langRef) onLanguagesChanged,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => BibleVersionBottomSheet(
      initialLanguage: initialLanguage,
      initialLangRef: initialLangRef,
      initialVersion: initialVersion,
      onVersionSelected: onVersionSelected,
      onLanguagesChanged: onLanguagesChanged,
    ),
  );
}
