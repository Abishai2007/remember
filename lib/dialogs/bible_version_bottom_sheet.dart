import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/models/bibles/bibles.dart';
import 'package:remem_me/services/bible_service.dart';

import '../util/build_context.dart';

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
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _language = widget.initialLanguage.toString();
    _langRef = widget.initialLangRef.toString();
    _selectedVersion = widget.initialVersion;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  List<MapEntry<String, BibleVersion>> get _filteredVersions {
    final versions = I<BibleService>().versions;
    if (versions == null) return [];

    var entries = versions.entries.toList()
      ..sort((a, b) => a.value.name!.compareTo(b.value.name!));

    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      entries = entries.where((e) =>
        e.value.name!.toLowerCase().contains(query) ||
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
        if (_scrollController.hasClients) {
          // Approximate item height ~56px (ListTile default)
          _scrollController.animateTo(
            index * 56.0,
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

    setState(() {
      _isLoading = false;
      _selectedVersion = null; // Clear selection when language changes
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

  /// Build reference language map, ensuring current value is included
  Map<String, String> _buildLangRefItems(BuildContext context) {
    final items = langRefMap(context);
    // Add current value if not in the standard list
    if (!items.containsKey(_langRef)) {
      items[_langRef] = localeNameOf(context, _langRef);
    }
    return items;
  }

  /// Build Bible language map, ensuring current value is included
  Map<String, String> _buildLanguageItems(BuildContext context) {
    final items = languageMap(context);
    // Add current value if not in the standard list
    if (!items.containsKey(_language)) {
      items[_language] = localeNameOf(context, _language);
    }
    return items;
  }

  @override
  Widget build(BuildContext context) {
    final t8 = L10n.of(context).t8;
    final filteredVersions = _filteredVersions;

    // Scroll to selected item on first build when versions are available
    if (filteredVersions.isNotEmpty && !_hasScrolledToSelected && _selectedVersion != null) {
      _scrollToSelected();
    }

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.9,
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
              Container(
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
                              t8('Bible.select'),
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
              ),
              const Divider(height: 1),

              // Language selectors row
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        key: ValueKey('langRef_$_langRef'),
                        decoration: InputDecoration(
                          labelText: t8('Verse.references'),
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        // ignore: deprecated_member_use
                        value: _langRef,
                        isExpanded: true,
                        items: _buildLangRefItems(context).entries
                            .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value, overflow: TextOverflow.ellipsis)))
                            .toList(),
                        onChanged: (value) => _onRefLanguageChanged(value!),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        key: ValueKey('language_$_language'),
                        decoration: InputDecoration(
                          labelText: t8('Verse.passages'),
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        // ignore: deprecated_member_use
                        value: _language,
                        isExpanded: true,
                        items: _buildLanguageItems(context).entries
                            .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value, overflow: TextOverflow.ellipsis)))
                            .toList(),
                        onChanged: (value) => _onBibleLanguageChanged(value!),
                      ),
                    ),
                  ],
                ),
              ),

              // Search field
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: t8('Button.search'),
                    prefixIcon: const Icon(Icons.search),
                    isDense: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    filled: true,
                  ),
                  onChanged: (value) => setState(() {
                    _searchQuery = value;
                    _hasScrolledToSelected = false; // Allow re-scroll after search clear
                  }),
                ),
              ),

              // Version list
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : filteredVersions.isEmpty
                        ? Center(
                            child: Text(
                              t8('Setting.speech.voice.noResults'),
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: Colors.grey,
                              ),
                            ),
                          )
                        : ListView.builder(
                            controller: _scrollController,
                            itemCount: filteredVersions.length,
                            itemBuilder: (context, index) {
                              final entry = filteredVersions[index];
                              final isSelected = entry.key == _selectedVersion;
                              return ListTile(
                                title: Text(entry.value.name!),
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
                          ),
              ),
            ],
          ),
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
