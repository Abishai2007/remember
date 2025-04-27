class BibleSite {
  final String name;
  final String url;
  final String pattern;
  final Map<String, String> removeClutter;
  final Map<String, String> removeNumbers;
  final Map<String, String> keepNumbers;
  final String charset; // todo: Ignored. Can be removed.
  final bool cors;
  final String? display;

  BibleSite(this.name, this.url, this.pattern,
      {required this.removeClutter,
      required this.removeNumbers,
      required this.keepNumbers,
      required this.charset,
      required this.cors,
      this.display});

  static BibleSite? fromJson(Map<String, dynamic> json) {
    if (json['name'] == null ||
        json['url'] == null ||
        json['pattern'] == null) {
      return null;
    }
    return BibleSite(
      json['name'] as String,
      json['url'] as String,
      json['pattern'] as String,
      removeClutter: Map<String, String>.from(json['removeClutter'] ?? {}),
      removeNumbers: Map<String, String>.from(json['removeNumbers'] ?? {}),
      keepNumbers: Map<String, String>.from(json['keepNumbers'] ?? {}),
      charset: json['charset'] ?? 'utf-8',
      cors: json['cors'] as bool? ?? true,
      display: json['display'] as String?,
    );
  }
}
