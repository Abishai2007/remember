import 'bible_site.dart';

class BibleVersion {
  final String name;
  final String language;
  final String tag;
  final BibleSite site;
  final Map<int, String> books;

  BibleVersion(this.name, this.language, this.tag, this.site, this.books);

  static BibleVersion fromJson(Map<String, Object> json) {
    return BibleVersion(json['name'], json['language'], json['tag'], json['site'], json['bookTags']
    );
  }
}