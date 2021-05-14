import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:remem_me/models/bibles/bibles.dart';
import 'package:remem_me/models/models.dart';

import 'verse_service.dart';

// const BIBLE_SERVER = '192.168.1.110:8002'; // lan
// const BIBLE_SERVER = '192.168.105.224:8002'; // lan
const BIBLE_SERVER = 'bible.remem.me'; // production
const BIBLE_PROXY_PATH = 'proxy/'
    '?version=%(tag)s&book=%(book)s&chap=%(chap)d&verses=%(start)d-%(end)d';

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

  BibleQuery bibleQuery(
      String versionKey, String reference, Map<String, Book> books) {
    final book = VerseService().book(reference, books);
    final chapter = VerseService().chapter(reference);
    final first = VerseService().first(reference);
    final last = VerseService().last(reference);
    BibleVersion version = versions[versionKey];
    if (version != null && ![book, chapter, first].contains(0)) {
      return BibleQuery(
          version, book.key, chapter, first, last > 0 ? last : first);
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
  Uri _proxyUri;
  final BibleVersion version;
  final String bookKey;
  final int chapter;
  final int first;
  final int last;

  Uri get uri {
    return _uri;
  }

  Uri get proxyUri {
    return _proxyUri;
  }

  BibleQuery(this.version, this.bookKey, this.chapter, this.first, this.last) {
    _uri = _getUri();
    _proxyUri = _getProxyUri();
  }

  Future<String> get() async {
    final response = await http.get(uri);
    print('Response status: ${response.statusCode}');
    print('Response body: ${response.body}');
    final pattern = RegExp(interpolate(version.site.pattern, true));
    var result = pattern.firstMatch(response.body)[0];

    final replacements = {
      ...version.site.keepNumbers,
      ...version.site.removeClutter
    };
    replacements.forEach((key, value) {
      result = result.replaceAll(RegExp(key), value);
    });
    return result;
  }

  Uri _getUri() {
    final path = interpolate(version.site.path);
    return Uri.https(version.site.host, path);
  }

  Uri _getProxyUri() {
    return Uri.https(BIBLE_SERVER, interpolate(BIBLE_PROXY_PATH));
  }

  String interpolate(String text, [bool lastPlusOne = false]) {
    return text.replaceAll('%(tag)s', version.tag)
        .replaceAll('%(book)s', version.books[bookKey])
        .replaceAll('%(chap)d', chapter.toString())
        .replaceAll('%(start)d', first.toString())
        .replaceAll('%(end)d', (lastPlusOne ? last + 1 : last).toString());
  }
}
