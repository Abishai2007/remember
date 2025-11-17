import 'package:flutter/material.dart';
import 'package:repository/repository.dart';
import 'package:remem_me/services/tts_service.dart';
import 'package:app_core/app_core.dart';

/// Bottom sheet for selecting TTS voices
class VoiceSelector extends StatefulWidget {
  final Locale locale;
  final Voice? initialVoice;
  final List<Voice> availableVoices;
  final Function(Voice) onVoiceSelected;

  const VoiceSelector({
    super.key,
    required this.locale,
    this.initialVoice,
    required this.availableVoices,
    required this.onVoiceSelected,
  });

  @override
  State<VoiceSelector> createState() => _VoiceSelectorState();
}

class _VoiceSelectorState extends State<VoiceSelector> {
  String _searchQuery = '';
  Voice? _selectedVoice;
  final Set<String> _expandedLocales = {};

  @override
  void initState() {
    super.initState();
    _selectedVoice = widget.initialVoice;
    // Auto-expand the section containing the current locale
    if (widget.initialVoice != null) {
      _expandedLocales.add(widget.initialVoice!.idiom);
    }
    // Also expand the target locale
    _expandedLocales.add(widget.locale.toLanguageTag());
  }

  /// Group voices by locale (idiom)
  Map<String, List<Voice>> get _groupedVoices {
    final groups = <String, List<Voice>>{};
    for (final voice in widget.availableVoices) {
      groups.putIfAbsent(voice.idiom, () => []).add(voice);
    }
    return groups;
  }

  /// Filter voices based on search query
  Map<String, List<Voice>> get _filteredVoices {
    if (_searchQuery.isEmpty) {
      return _groupedVoices;
    }

    final query = _searchQuery.toLowerCase();
    final filtered = <String, List<Voice>>{};

    for (final entry in _groupedVoices.entries) {
      final matchingVoices = entry.value.where((voice) {
        return voice.name.toLowerCase().contains(query) ||
            voice.idiom.toLowerCase().contains(query);
      }).toList();

      if (matchingVoices.isNotEmpty) {
        filtered[entry.key] = matchingVoices;
      }
    }

    return filtered;
  }

  void _toggleLocale(String locale) {
    setState(() {
      if (_expandedLocales.contains(locale)) {
        _expandedLocales.remove(locale);
      } else {
        _expandedLocales.add(locale);
      }
    });
  }

  Future<void> _previewVoice(Voice voice) async {
    try {
      final ttsService = I<TtsService>();
      // Get sample text for the locale
      final sampleText = _getSampleText(widget.locale);

      // Set voice and speak using preview mode (won't affect paused/playing state)
      await ttsService.setVoice(voice);
      await ttsService.speakPreview(sampleText);
    } catch (e) {
      // Silently handle preview errors
    }
  }

  String _getSampleText(Locale locale) {
    // Return sample text in the appropriate language
    switch (locale.languageCode) {
      case 'en':
        return 'This is a voice preview.';
      case 'es':
        return 'Esta es una vista previa de voz.';
      case 'fr':
        return 'Ceci est un aperçu vocal.';
      case 'de':
        return 'Dies ist eine Stimmvorschau.';
      case 'it':
        return 'Questa è un\'anteprima vocale.';
      case 'pt':
        return 'Esta é uma prévia de voz.';
      case 'nl':
        return 'Dit is een stemvoorbeeld.';
      case 'ru':
        return 'Это предварительный просмотр голоса.';
      case 'zh':
        return '这是语音预览。';
      case 'ja':
        return 'これは音声プレビューです。';
      case 'ko':
        return '음성 미리보기입니다.';
      case 'ar':
        return 'هذه معاينة صوتية.';
      case 'he':
        return 'זוהי תצוגה מקדימה של קול.';
      default:
        return 'Voice preview';
    }
  }

  @override
  Widget build(BuildContext context) {
    final t8 = L10n.of(context).t8;
    final filteredVoices = _filteredVoices;

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.95,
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
                              t8('Setting.speech.voice.select'),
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

              // Search bar
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: t8('Setting.speech.voice.search'),
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                      // Auto-expand all groups when searching
                      if (value.isNotEmpty) {
                        _expandedLocales.addAll(filteredVoices.keys);
                      }
                    });
                  },
                ),
              ),

              // Voice list
              Expanded(
                child: filteredVoices.isEmpty
                    ? Center(
                        child: Text(
                          t8('Setting.speech.voice.noResults'),
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: Colors.grey,
                              ),
                        ),
                      )
                    : ListView.builder(
                        controller: scrollController,
                        itemCount: filteredVoices.length,
                        itemBuilder: (context, index) {
                          final entry = filteredVoices.entries.elementAt(index);
                          final locale = entry.key;
                          final voices = entry.value;
                          final isExpanded = _expandedLocales.contains(locale);

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Locale header
                              InkWell(
                                onTap: () => _toggleLocale(locale),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        isExpanded
                                            ? Icons.expand_more
                                            : Icons.chevron_right,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          locale,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.bold,
                                              ),
                                        ),
                                      ),
                                      Text(
                                        '${voices.length}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color: Colors.grey,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              // Voice items with numbering for duplicates
                              if (isExpanded)
                                ...voices.asMap().entries.map((entry) {
                                  final index = entry.key;
                                  final voice = entry.value;

                                  // Count duplicates with same display name
                                  final duplicateCount = voices
                                      .where((v) => v.displayName == voice.displayName)
                                      .length;
                                  final needsNumbering = duplicateCount > 1;

                                  // Calculate this voice's number among duplicates
                                  int voiceNumber = 1;
                                  if (needsNumbering) {
                                    voiceNumber = voices
                                            .take(index + 1)
                                            .where((v) => v.displayName == voice.displayName)
                                            .length;
                                  }

                                  return _buildVoiceItem(voice, needsNumbering ? voiceNumber : null);
                                }),
                            ],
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

  Widget _buildVoiceItem(Voice voice, int? number) {
    final isSelected = _selectedVoice == voice;
    final displayName = number != null
        ? '${voice.displayName} #$number'
        : voice.displayName;
    final metadata = voice.metadataString;

    return ListTile(
      leading: Radio<Voice>(
        value: voice,
        groupValue: _selectedVoice,
        onChanged: (Voice? value) {
          if (value != null) {
            setState(() => _selectedVoice = value);
            widget.onVoiceSelected(value);
          }
        },
      ),
      title: Text(
        displayName,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: metadata.isNotEmpty
          ? Text(
              metadata,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            )
          : null,
      trailing: IconButton(
        icon: const Icon(Icons.play_arrow),
        tooltip: L10n.of(context).t8('Setting.speech.voice.preview'),
        onPressed: () => _previewVoice(voice),
      ),
      selected: isSelected,
      onTap: () {
        setState(() => _selectedVoice = voice);
        widget.onVoiceSelected(voice);
      },
    );
  }
}

/// Show voice selector bottom sheet
Future<Voice?> showVoiceSelector({
  required BuildContext context,
  required Locale locale,
  Voice? currentVoice,
  required List<Voice> voices,
}) {
  return showModalBottomSheet<Voice>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => VoiceSelector(
      locale: locale,
      initialVoice: currentVoice,
      availableVoices: voices,
      onVoiceSelected: (voice) => Navigator.pop(context, voice),
    ),
  );
}
