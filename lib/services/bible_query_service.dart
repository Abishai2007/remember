import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:remem_me/models/bibles/bibles.dart';
import 'package:remem_me/models/models.dart';

import 'verse_service.dart';

const BIBLE_SERVER = 'http://192.168.1.110:8002'; // lan
// const BIBLE_SERVER = 'http://192.168.105.224:8002'; // lan
// const BIBLE_SERVER = 'https://bible.remem.me'; // production
const BIBLE_PROXY_PATH =
    'proxy/?version=%(tag)s&book=%(book)s&chap=%(chap)d&verses=%(start)d-%(end)d';

/// Needs to be instantiated with a language before first use
class BibleQueryService {
  static BibleQueryService _instance;
  String _language;
  Map<String, BibleSite> sites;
  Map<String, BibleVersion> versions;
  Map<String, Map<String, String>> books;

  factory BibleQueryService([String lang]) {
    if (lang != null) {
      if (_instance == null) {
        _instance = BibleQueryService._internal();
      }
      _instance.language = lang;
    }
    return _instance;
  }

  BibleQueryService._internal();

  set language(String lang) {
    if (_language != lang) {
      _language = lang;
      _loadPatterns();
    }
  }

  Future<void> _loadPatterns() async {
    final uri = Uri.parse('$BIBLE_SERVER/patterns/$_language.json');
    final response = await http.get(uri);
    print('Response status: ${response.statusCode}');
    print('Response body: ${response.body}');
    final json = jsonDecode(response.body);
    books = _booksFromJson(json);
    sites = _sitesFromJson(json);
    versions = _versionsFromJson(json);
  }

  BibleQuery bibleQuery(
      String versionKey, String reference, Map<String, Book> books) {
    final book = VerseService().book(reference, books);
    final chapter = VerseService().chapter(reference);
    final first = VerseService().first(reference);
    final last = VerseService().last(reference);
    BibleVersion version = versions[versionKey];
    if (version != null && ![book, chapter, first].contains(0)) {
      return BibleQuery(versionKey, version, book.key, chapter, first,
          last > 0 ? last : first);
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
