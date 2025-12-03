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
    } else if (kIsWeb) {
      // Web voices (Windows/Edge) have names like:
      // "Microsoft Katja - German (Germany)"
      // "Google US English"
      // Extract the meaningful voice name

      // Pattern: "Microsoft {Name} - {Language}" → extract {Name}
      final microsoftMatch = RegExp(r'^Microsoft (\w+)').firstMatch(name);
      if (microsoftMatch != null) {
        return microsoftMatch.group(1)!.toLowerCase();
      }

      // Pattern: "Google {Language}" → use as-is but lowercase
      if (name.startsWith('Google ')) {
        return name.substring(7).toLowerCase();
      }

      // Fallback: use full name
      return name;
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
  // Only compare name and idiom for equality - other fields are display metadata
  // This ensures saved voice preferences match platform voices correctly
  List<Object?> get props => [name, idiom];
}