class BibleSite {
  final String host;
  final String path;
  final String pattern;
  final Map<String, String> removeClutter;
  final Map<String, String> removeNumbers;
  final Map<String, String> keepNumbers;
  final String charset;
  final bool cors;

  BibleSite(this.host, this.path, this.pattern,
      {this.removeClutter = const {},
      this.removeNumbers = const {},
      this.keepNumbers = const {},
      this.charset = 'utf-8',
      this.cors = true});

  static BibleSite fromJson(Map<String, Object> json) {
    return BibleSite(
      json['host'],
      json['path'],
      json['pattern'],
      removeClutter: Map<String, String>.from(json['removeClutter']),
      removeNumbers: Map<String, String>.from(json['removeNumbers']),
      keepNumbers: Map<String, String>.from(json['keepNumbers']),
      charset: json['charset'],
      cors: json['cors'],
    );
  }
}
