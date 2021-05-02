import 'package:remem_me/models/bibles/bibles.dart';
import 'package:http/http.dart' as http;

class BibleQuery {
  Map<int, String> _bookTags;
  BibleSite _bibleSite;
  BibleVersion _bibleVersion;
  Uri _uri;
  final String version;
  final int book;
  final int chapter;
  final int from;
  final int until;

  Map<int, String> get bookTags {
    return _bookTags;
  }
  BibleSite get bibleSite {
    return _bibleSite;
  }
  BibleVersion get bibleVersion {
    return _bibleVersion;
  }
  Uri get uri {
    return _uri;
  }


  BibleQuery(this.version, this.book, this.chapter, this.from, this.until) {
    _bookTags = _getBookTags();
    _bibleSite = _getBibleSite();
    _bibleVersion = _getBibleVersion(bibleSite, _bookTags);
    _uri = _getUri();
  }

  Future<String> get(
      String version, int book, int chapter, int from, int until) async {
    final response = await http.get(uri);
    print('Response status: ${response.statusCode}');
    print('Response body: ${response.body}');
    return response.body;
  }



  Uri _getUri() {
      final path = bibleSite.pathTemplate
          .replaceAll('%(tag)s', _bibleVersion.tag)
          .replaceAll('%(book)s', _bookTags[book])
          .replaceAll('%(chap)d', chapter.toString())
          .replaceAll('%(from)d', from.toString())
          .replaceAll('%(until)d', until.toString());
      return Uri.https(bibleSite.domain, path);
  }

  BibleVersion _getBibleVersion(
      BibleSite bibleSite, Map<int, String> bookTags) {
    return BibleVersion(
        "English Standard Version", "en", "59", bibleSite, bookTags);
  }

  BibleSite _getBibleSite() {
    return BibleSite("www.bible.com", "bible/%(tag)s/%(book)s.%(chap)d",
        "<span class=\"label\">%(start)d</span>.*?(?=(<span class=\"label\">%(end)d</span>|</div></div></div>))",
        generalReplacements: [
          {"<span class=\"heading\">.*?</span>": ""},
          {"<span class=\"note \\w+\">(.|\\n)*?</span></span>": ""},
          {"(?s)<a .*?</a>": ""},
          {
            "<span class=\"verse v\\d+\" data-usfm=\"\\w+\\.\\d+\\.\\d+\">":
                "<br/>"
          },
        ]);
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
