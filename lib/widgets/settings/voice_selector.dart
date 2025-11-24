import 'dart:async';
import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:remem_me/services/tts_service.dart';
import 'package:remem_me/util/build_context.dart';
import 'package:repository/repository.dart';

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
  Completer<void>? _previewInterruptCompleter;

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

    // Register cancel handler for completer
    I<TtsService>().registerCancelHandler('preview', () async {
      _previewInterruptCompleter?.complete();
    });

    // Register interrupt handler for preview context
    I<TtsService>().registerInterruptHandler('preview', () async {
      _previewInterruptCompleter = Completer<void>();
      await I<TtsService>().stop();
      await _previewInterruptCompleter!.future;  // Wait for cancel to fire
      _previewInterruptCompleter = null;
    });
  }

  @override
  void dispose() {
    I<TtsService>().unregisterHandlers('preview');
    super.dispose();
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

      // Set voice and speak using 'preview' key (will pause any active playback)
      await ttsService.setVoice(voice);
      await ttsService.speakText('preview', sampleText, widget.locale);
    } catch (e) {
      // Silently handle preview errors
    }
  }

  String _getSampleText(Locale locale) {
    // Try exact match first (e.g., zh_Hans_CN)
    final exactMatch = BIBLE_DEFAULTS[locale.toString()];
    if (exactMatch != null) return exactMatch.sample;

    // Try language-only match (e.g., zh_Hans from zh_Hans_CN locale)
    final langMatch = BIBLE_DEFAULTS[locale.languageCode];
    if (langMatch != null) return langMatch.sample;

    // Fallback to English
    return BIBLE_DEFAULTS['en']!.sample;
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
                    : RadioGroup<Voice>(
                        groupValue: _selectedVoice,
                        onChanged: (Voice? value) {
                          if (value != null) {
                            setState(() => _selectedVoice = value);
                            widget.onVoiceSelected(value);
                          }
                        },
                        child: ListView.builder(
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
                                          localeNameOf(context, locale),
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

                              // Voice items with intrinsic labels
                              if (isExpanded)
                                ...voices.map((voice) => _buildVoiceItem(voice)),
                            ],
                          );
                        },
                      ),
                    ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Format voice metadata badges (Online/Offline, Quality, Gender)
  String _formatMetadata(BuildContext context, Voice voice) {
    final t8 = L10n.of(context).t8;
    final metadata = <String>[];

    // Online/Offline indicator for Android
    if (!kIsWeb && Platform.isAndroid) {
      // Prefer the explicit networkRequired flag; fall back to name heuristic for backward compatibility
      final bool isNetwork =
          (voice.networkRequired != null) ? voice.networkRequired! : voice.name.contains('-network');
      metadata.add(isNetwork
        ? t8('Voice.connection.online')
        : t8('Voice.connection.offline'));
    }

    // Quality badge for notable quality levels
    if (voice.quality != null) {
      final qualityKey = _getQualityKey(voice.quality!);
      if (qualityKey != null) {
        metadata.add(t8(qualityKey));
      }
    }

    // Gender badge
    final genderKey = _getGenderKey(voice);
    if (genderKey != null) {
      metadata.add(t8(genderKey));
    }

    return metadata.join(' • ');
  }

  /// Get L10n key for voice quality
  String? _getQualityKey(String quality) {
    final q = quality.toLowerCase();
    if (q.contains('very high') || q == 'premium') return 'Voice.quality.premium';
    if (q == 'enhanced' || q == 'high') return 'Voice.quality.enhanced';
    if (q.contains('very low')) return 'Voice.quality.veryLow';
    if (q == 'low') return 'Voice.quality.low';
    if (q == 'normal') return 'Voice.quality.normal';
    if (q == 'default') return 'Voice.quality.default';
    return null;
  }

  /// Get L10n key for voice gender
  String? _getGenderKey(Voice voice) {
    if (voice.gender != null && voice.gender!.isNotEmpty) {
      final g = voice.gender!.toLowerCase();
      if (g == 'male') return 'Voice.gender.male';
      if (g == 'female') return 'Voice.gender.female';
    }

    // Try to parse from technical name (Google TTS pattern)
    if (voice.name.contains('#male')) return 'Voice.gender.male';
    if (voice.name.contains('#female')) return 'Voice.gender.female';

    return null;
  }

  Widget _buildVoiceItem(Voice voice) {
    final isSelected = _selectedVoice == voice;
    // Show intrinsic label only (locale is already in section header)
    final displayText = voice.intrinsicLabel;
    final metadata = _formatMetadata(context, voice);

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
        displayText,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: metadata.isNotEmpty
          ? Text(
              metadata,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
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
