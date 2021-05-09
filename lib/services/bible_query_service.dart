import 'dart:convert';

import 'package:remem_me/models/bibles/bibles.dart';
import 'package:http/http.dart' as http;
import 'package:remem_me/models/models.dart';

import 'verse_service.dart';

// const BIBLE_SERVER = '192.168.1.110:8002'; // lan
// const BIBLE_SERVER = '192.168.105.224:8002'; // lan
const BIBLE_SERVER = 'bible.remem.me'; // production

class BibleQueryService {
  static final BibleQueryService _instance = BibleQueryService._internal();
  Map<String, BibleSite> sites;
  Map<String, BibleVersion> versions;
  Map<String, Map<String, String>> books;

  factory BibleQueryService() {
    return _instance;
  }

  BibleQueryService._internal();

  void loadPatterns([String lang = 'de']) async {
    if (versions == null) {
      final uri = Uri.https(BIBLE_SERVER, 'patterns/$lang.json');
      final response = await http.get(uri);
      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');
      final json = jsonDecode(response.body);
      books = _booksFromJson(json);
      sites = _sitesFromJson(json);
      versions = _versionsFromJson(json);
    }
  }


  BibleQuery bibleQuery(String versionKey, String reference, Map<String, Book> books) {
    final book = VerseService().book(reference, books);
    final chapter = VerseService().chapter(reference);
    final first = VerseService().first(reference);
    final last = VerseService().last(reference);
    BibleVersion version = versions[versionKey];
    if(version != null && ![book, chapter, first].contains(0)) {
      int end = last > 0 ? last + 1 : first + 1;
      return BibleQuery(version, book.key, chapter, first, end);
    } else {
      return null;
    }
  }

  Map<String, BibleVersion> _versionsFromJson(json) {
    return Map<String, BibleVersion>.fromIterable(
      json['versions'].entries,
      key: (entry) => entry.key,
      value: (entry) => BibleVersion(
        entry.value['name'],
        entry.value['language'],
        entry.value['tag'],
        sites[entry.value['site']],
        books[entry.value['books']],
      ),
    );
  }

  Map<String, BibleSite> _sitesFromJson(json) {
    return Map<String, BibleSite>.fromIterable(
      json['sites'].entries,
      key: (entry) => entry.key,
      value: (entry) => BibleSite.fromJson(entry.value),
    );
  }

  Map<String, Map<String, String>> _booksFromJson(json) {
    return Map<String, Map<String, String>>.fromIterable(
      json['books'].entries,
      key: (books) => books.key,
      value: (books) => Map<String, String>.from(books.value),
    );
  }
}

class BibleQuery {
  Uri _uri;
  final BibleVersion version;
  final String bookKey;
  final int chapter;
  final int start;
  final int end;

  Uri get uri {
    return _uri;
  }

  BibleQuery(this.version, this.bookKey, this.chapter, this.start, this.end) {
    _uri = _getUri();
  }

  Future<String> get() async {
    final response = await http.get(uri);
    print('Response status: ${response.statusCode}');
    print('Response body: ${response.body}');
    final pattern = RegExp(interpolate(version.site.pattern, true));
    var result = pattern.firstMatch(response.body)[0];

    final replacements = {"<h\\d.*?</h\\d>": "", "(<br.*?>|</?p>)": "<br />", "<(?!br.*?).*?>": "", "&nbsp;": " ",
      "\\s+": " ", "\\*": "", "(<br />\\s*)+": "<br />", ...version.site.keepNumbers, ...version.site.removeClutter };
    replacements.forEach((key, value) {
      result = result.replaceAll(RegExp(key), value);
    });
    return result;
  }

  Uri _getUri() {
    final path = interpolate(version.site.path, false);
    return Uri.https(version.site.host, path);
  }

  String interpolate(String text, [bool endIncluded = false]) {
    return text.replaceAll('%(tag)s', version.tag)
        .replaceAll('%(book)s', version.books[bookKey])
        .replaceAll('%(chap)d', chapter.toString())
        .replaceAll('%(start)d', start.toString())
        .replaceAll('%(end)d', (endIncluded ? end : end - 1).toString());
  }
}
