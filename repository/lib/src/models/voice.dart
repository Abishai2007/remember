import 'package:equatable/equatable.dart';

class Voice extends Equatable {
  final String name;
  final String idiom;
  final String? quality;      // e.g., "enhanced", "premium", "default"
  final String? gender;       // e.g., "male", "female", "unspecified"
  final String? identifier;   // Platform-specific unique identifier

  const Voice({
    required this.name,
    required this.idiom,
    this.quality,
    this.gender,
    this.identifier,
  });

  static Voice? parse(String str) {
    if (!str.contains('|')) return null;    // RETURN
    final parts = str.split('|');
    return Voice(name: parts[0].trim(), idiom: parts[1].trim());
  }

  /// Display name without locale suffix (for cleaner UI)
  String get displayName => name;

  /// Get quality display string
  String? get qualityDisplay {
    if (quality == null) return null;
    switch (quality!.toLowerCase()) {
      case 'enhanced':
        return 'Enhanced';
      case 'premium':
        return 'Premium';
      case 'default':
        return 'Default';
      default:
        return quality;
    }
  }

  @override
  String toString() => '$name | $idiom';

  @override
  List<Object?> get props => [name, idiom, quality, gender, identifier];
}