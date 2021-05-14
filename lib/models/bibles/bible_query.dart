import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:remem_me/services/bible_query_service.dart';
import 'bibles.dart';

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

  BibleQuery(this.version, this.bookKey, this.chapter, this.first, this.last) {
    _uri = _getUri();
    _proxyUri = _getProxyUri();
  }

  Future<String> get() async {
    final response =
        await http.get(!kIsWeb || version.site.cors ? _uri : _proxyUri);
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
    return text
        .replaceAll('%(tag)s', version.tag)
        .replaceAll('%(book)s', version.books[bookKey])
        .replaceAll('%(chap)d', chapter.toString())
        .replaceAll('%(start)d', first.toString())
        .replaceAll('%(end)d', (lastPlusOne ? last + 1 : last).toString());
  }
}
