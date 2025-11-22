import 'dart:io';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class Voice extends Equatable {
  final String name;
  final String idiom;
  final String? quality;         // e.g., "enhanced", "premium", "default", "very high", "high", "normal"
  final String? gender;          // e.g., "male", "female", "unspecified"
  final String? identifier;      // Platform-specific unique identifier
  final bool? networkRequired;   // Whether voice requires network/download (Android)
  final String? features;        // Tab-separated features list (Android) - includes "notInstalled" flag

  const Voice({
    required this.name,
    required this.idiom,
    this.quality,
    this.gender,
    this.identifier,
    this.networkRequired,
    this.features,
  });

  static Voice? parse(String str) {
    if (!str.contains('|')) return null;    // RETURN
    final parts = str.split('|').map((e) => e.trim()).toList();
    return Voice(
      name: parts[0],
      idiom: parts[1],
      identifier: parts.length > 2 && parts[2].isNotEmpty ? parts[2] : null,
      quality: parts.length > 3 && parts[3].isNotEmpty ? parts[3] : null,
      gender: parts.length > 4 && parts[4].isNotEmpty ? parts[4] : null,
      networkRequired: parts.length > 5 && parts[5].isNotEmpty
          ? parts[5].toLowerCase() == 'true'
          : null,
      features: parts.length > 6 && parts[6].isNotEmpty ? parts[6] : null,
    );
  }

  /// Get user-friendly display name based on platform
  /// For iOS: Shows friendly name (e.g., "Karen")
  /// For Android: Shows formatted locale + metadata (e.g., "Spanish (Spain) • Online")
  String get displayName {
    // iOS voices already have friendly names
    if (!kIsWeb && Platform.isIOS) {
      return name;
    }

    // Android/Web: Use locale as primary display
    // Technical names like "es-es-x-eea-network" are not user-friendly
    return _formatLocaleName();
  }

  /// Check if voice is installed and usable (Android only)
  /// Returns true if voice data is downloaded, false if it will cause error -7
  bool get isInstalled {
    if (features == null) return true; // iOS/Web - all listed voices work
    return !features!.contains('notInstalled');
  }

  /// Get intrinsic label for distinguishing voices
  /// Returns a stable, unique identifier derived from voice properties
  /// For iOS: Uses friendly name (e.g., "Monica")
  /// For Android/Web: Uses abbreviated identifier (e.g., "eea-network")
  String get intrinsicLabel {
    // iOS voices have friendly names
    if (!kIsWeb && Platform.isIOS) {
      return name;
    }

    // Android/Web: Use abbreviated identifier (always unique)
    return _abbreviateIdentifier();
  }

  /// Get metadata badges for subtitle display
  String get metadataString {
    final metadata = <String>[];

    // Add online/offline indicator for Android (most important)
    if (!kIsWeb && Platform.isAndroid) {
      metadata.add(_isNetworkVoice() ? 'Online' : 'Offline');
    }

    // Add quality indicator for notable quality levels
    if (quality != null) {
      final q = quality!.toLowerCase();
      if (q.contains('very high') || q == 'premium' || q == 'enhanced') {
        final badge = _getQualityBadge();
        if (badge.isNotEmpty) metadata.add(badge);
      }
    }

    // Add gender if parsed from technical name
    final genderBadge = _getGenderBadge();
    if (genderBadge != null) {
      metadata.add(genderBadge);
    }

    return metadata.join(' • ');
  }

  /// Get display name with metadata badges (deprecated, use displayName + metadataString)
  @Deprecated('Use displayName for title and metadataString for subtitle')
  String get displayNameWithMetadata {
    final baseName = displayName;
    final meta = metadataString;
    return meta.isEmpty ? baseName : '$baseName • $meta';
  }

  /// Format locale code to friendly name
  String _formatLocaleName() {
    // Basic locale formatting (can be enhanced with LocaleNames if context available)
    try {
      final parts = idiom.split('-');
      if (parts.isEmpty) return idiom;

      final language = parts[0].toLowerCase();
      final region = parts.length > 1 ? parts[1].toUpperCase() : null;

      // Common language mappings
      final languageNames = {
        'en': 'English',
        'es': 'Spanish',
        'fr': 'French',
        'de': 'German',
        'it': 'Italian',
        'pt': 'Portuguese',
        'nl': 'Dutch',
        'ru': 'Russian',
        'ja': 'Japanese',
        'ko': 'Korean',
        'zh': 'Chinese',
        'cmn': 'Mandarin',
        'ar': 'Arabic',
        'hi': 'Hindi',
        'da': 'Danish',
        'sv': 'Swedish',
        'no': 'Norwegian',
        'nb': 'Norwegian Bokmål',
        'nn': 'Norwegian Nynorsk',
        'fi': 'Finnish',
        'pl': 'Polish',
        'cs': 'Czech',
        'hu': 'Hungarian',
        'ro': 'Romanian',
        'tr': 'Turkish',
        'he': 'Hebrew',
        'th': 'Thai',
        'vi': 'Vietnamese',
      };

      final langName = languageNames[language] ?? language.toUpperCase();

      if (region != null && region.isNotEmpty) {
        return '$langName ($region)';
      }
      return langName;
    } catch (e) {
      return idiom;
    }
  }

  /// Check if this is a network-based voice (Android)
  bool _isNetworkVoice() {
    return name.contains('-network');
  }

  /// Abbreviate identifier to extract meaningful, unique part
  /// Examples:
  /// - "com.apple.ttsbundle.Monica-compact" → "monica-compact"
  /// - "com.apple.speech.synthesis.voice.jorge" → "jorge"
  /// - "es-es-x-eea-network" → "eea-network"
  /// - "es-es-x-eea#female_2-local" → "eea-female-2-local"
  /// - "com.example.language" → "language-female" (enhanced with metadata)
  String _abbreviateIdentifier() {
    String result;

    if (identifier != null && identifier!.isNotEmpty) {
      // Extract last meaningful part from identifier (after last dot or slash)
      final parts = identifier!.split(RegExp(r'[./]'));
      var lastPart = parts.last;

      // Clean up: replace special chars with hyphens, lowercase
      result = lastPart
          .replaceAll('_', '-')
          .replaceAll('#', '-')
          .toLowerCase();
    } else if (name.contains('x-')) {
      // Fallback: abbreviate name
      // Name pattern: "es-es-x-eea-network" or "es-es-x-eea#female_2-local"
      final parts = name.split('x-');
      result = parts.last;
      result = result
          .replaceAll('#', '-')
          .replaceAll('_', '-')
          .toLowerCase();
    } else {
      // Last resort: use last segment of name
      final parts = name.split('-');
      result = parts.last.toLowerCase();
    }

    // Enhance generic labels with metadata
    const genericTerms = {'language', 'voice', 'tts', 'speech', 'engine'};
    if (genericTerms.contains(result)) {
      final parts = <String>[result];

      // Add gender if available
      if (gender != null && gender!.isNotEmpty) {
        parts.add(gender!.toLowerCase());
      }

      // Add quality if notable (not 'normal' or 'default')
      if (quality != null && quality!.isNotEmpty) {
        final q = quality!.toLowerCase();
        if (!q.contains('normal') && !q.contains('default')) {
          parts.add(q.replaceAll(' ', '-'));
        }
      }

      // If still just the generic term, prefix with locale
      if (parts.length == 1) {
        return '${idiom.split('-').first}-$result';
      }

      return parts.join('-');
    }

    return result;
  }

  /// Get quality badge string
  String _getQualityBadge() {
    if (quality == null) return '';
    final q = quality!.toLowerCase();
    if (q.contains('very high') || q == 'premium') return 'Premium';
    if (q == 'enhanced' || q == 'high') return 'Enhanced';
    return '';
  }

  /// Extract gender from technical voice name (Android)
  String? _getGenderBadge() {
    if (gender != null && gender!.isNotEmpty) {
      return gender![0].toUpperCase() + gender!.substring(1).toLowerCase();
    }

    // Try to parse from technical name (Google TTS pattern)
    if (name.contains('#male')) return 'Male';
    if (name.contains('#female')) return 'Female';

    return null;
  }

  /// Get quality display string
  String? get qualityDisplay {
    if (quality == null) return null;
    final q = quality!.toLowerCase();
    if (q.contains('very high')) return 'Very High';
    if (q.contains('very low')) return 'Very Low';

    switch (q) {
      case 'enhanced':
        return 'Enhanced';
      case 'premium':
        return 'Premium';
      case 'default':
        return 'Default';
      case 'high':
        return 'High';
      case 'normal':
        return 'Normal';
      case 'low':
        return 'Low';
      default:
        return quality![0].toUpperCase() + quality!.substring(1);
    }
  }

  @override
  String toString() {
    // Serialize all fields to preserve voice properties across save/load
    final parts = [
      name,
      idiom,
      identifier ?? '',
      quality ?? '',
      gender ?? '',
      networkRequired != null ? networkRequired.toString() : '',
      features ?? '',
    ];
    return parts.join(' | ');
  }

  @override
  List<Object?> get props => [name, idiom, quality, gender, identifier, networkRequired, features];
}