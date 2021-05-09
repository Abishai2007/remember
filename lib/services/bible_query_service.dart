import 'dart:convert';

import 'package:remem_me/models/bibles/bibles.dart';
import 'package:http/http.dart' as http;
import 'package:remem_me/models/models.dart';

import 'verse_service.dart';

// const BIBLE_SERVER = '192.168.1.110:8002'; // lan
const BIBLE_SERVER = '192.168.105.224:8002'; // lan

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
      final uri = Uri.http(BIBLE_SERVER, 'patterns/$lang.json');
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

  BibleVersion _getBibleVersion(
      BibleSite bibleSite, Map<String, String> bookTags) {
    return BibleVersion(
        "English Standard Version", "en", "59", bibleSite, bookTags);
  }

  BibleSite _getBibleSite() {
    return BibleSite(
      "www.bible.com",
      "bible/%(tag)s/%(book)s.%(chap)d",
      "<span class=\"label\">%(start)d</span>.*?(?=(<span class=\"label\">%(end)d</span>|</div></div></div>))",
      removeClutter: {
        "<span class=\"heading\">.*?</span>": "",
        "<span class=\"note \\w+\">(.|\\n)*?</span></span>": "",
        "(?s)<a .*?</a>": "",
        "<span class=\"verse v\\d+\" data-usfm=\"\\w+\\.\\d+\\.\\d+\">": "<br/>"
      },
    );
  }

  Map<int, String> _getBookTags() {
    return {
      1: "gen",
      2: "exo",
      3: "lev",
      4: "num",
      5: "deu",
      6: "jos",
      7: "jdg",
      8: "rut",
      9: "1sa",
      10: "2sa",
      11: "1ki",
      12: "2ki",
      13: "1ch",
      14: "2ch",
      15: "ezr",
      16: "neh",
      17: "est",
      18: "job",
      19: "psa",
      20: "pro",
      21: "ecc",
      22: "sng",
      23: "isa",
      24: "jer",
      25: "lam",
      26: "ezk",
      27: "dan",
      28: "hos",
      29: "jol",
      30: "amo",
      31: "oba",
      32: "jon",
      33: "mic",
      34: "nam",
      35: "hab",
      36: "zep",
      37: "hag",
      38: "zec",
      39: "mal",
      40: "jdt",
      41: "wis",
      42: "tob",
      43: "sir",
      44: "bar",
      45: "1ma",
      46: "2ma",
      60: "mat",
      61: "mrk",
      62: "luk",
      63: "jhn",
      64: "act",
      65: "rom",
      66: "1co",
      67: "2co",
      68: "gal",
      69: "eph",
      70: "php",
      71: "col",
      72: "1th",
      73: "2th",
      74: "1ti",
      75: "2ti",
      76: "tit",
      77: "phm",
      78: "heb",
      79: "jas",
      80: "1pe",
      81: "2pe",
      82: "1jn",
      83: "2jn",
      84: "3jn",
      85: "jud",
      86: "rev"
    };
  }
}
