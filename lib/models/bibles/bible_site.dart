class BibleSite {
  final String domain;
  final String pathTemplate;
  final String patternTemplate;
  final List<Map<String, String>> generalReplacements;
  final List<Map<String, String>> numberReplacements;
  final List<Map<String, String>> noNumberReplacements;
  final String charset;

  BibleSite(this.domain, this.pathTemplate, this.patternTemplate,
      {this.generalReplacements = const [],
      this.numberReplacements = const [],
      this.noNumberReplacements = const [],
      this.charset = 'utf-8'});
}
