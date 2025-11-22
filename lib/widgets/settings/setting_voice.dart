import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_localized_locales/flutter_localized_locales.dart';
import 'package:repository/repository.dart';
import 'package:app_core/app_core.dart';

/// Setting widget for voice selection
/// Follows the Row + Tooltip pattern used by all other setting widgets
class SettingVoice extends StatelessWidget {
  final IconData icon;
  final String tooltip;  // Tooltip message (already localized)
  final Voice? currentVoice;
  final VoidCallback onTap;

  const SettingVoice({
    super.key,
    required this.icon,
    required this.tooltip,
    this.currentVoice,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Tooltip(message: tooltip, child: Icon(icon)),
      Expanded(
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Row(
              children: [
                Expanded(child: _buildVoiceDisplay(context)),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ),
      ),
    ]);
  }

  Widget _buildVoiceDisplay(BuildContext context) {
    if (currentVoice == null) {
      return Text(
        L10n.of(context).t8('Setting.speech.voice.empty'),
        style: Theme.of(context).textTheme.bodyMedium,
      );
    }

    // Title: intrinsicLabel (e.g., "Monica" on iOS, "language-high" on Android)
    final title = currentVoice!.intrinsicLabel;

    // Subtitle: language formatted from idiom (e.g., "Spanish (ES)")
    final subtitle = _formatLanguage(context, currentVoice!.idiom);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.bodyMedium,
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
        ),
        Text(
          subtitle,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
        ),
      ],
    );
  }

  /// Format idiom to friendly language name (e.g., "es-ES" → "Spanish (ES)")
  /// Uses LocaleNames for localized language name + country code
  String _formatLanguage(BuildContext context, String idiom) {
    final locale = TextUtil.toLocale(idiom);

    // Get localized language name (e.g., "Spanish", "Español")
    final languageName = LocaleNames.of(context)?.nameOf(locale.languageCode)
        ?? locale.languageCode.toUpperCase();

    // Add country code if present (e.g., "Spanish (ES)")
    if (locale.countryCode != null && locale.countryCode!.isNotEmpty) {
      return '$languageName (${locale.countryCode})';
    }

    return languageName;
  }
}
