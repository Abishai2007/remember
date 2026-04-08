import 'dart:convert';
import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:html_unescape/html_unescape_small.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:remem_me/services/bible_service.dart';
import 'package:remem_me/services/text_service.dart';
import 'package:remem_me/util/verse_util.dart';
import 'package:remem_me/models/book.dart';
import 'package:repository/repository.dart';
import 'bibles.dart';
import 'package:app_core/app_core.dart';

class BibleQuery {
  final server = I<Settings>().getOrDefault(Settings.BIBLE_SERVER);
  late final Uri _uri;
  late final Uri _proxyUri;
  late final Uri _display;
  final BibleVersion version;
  final String bookKey;
  final int chapter;
  final int first;
  final int last;

  Uri get uri {
    return _uri;
  }

  Uri get display {
    return _display;
  }

  BibleQuery(versionKey, this.version, this.bookKey, this.chapter, this.first,
      this.last) {
    _uri = _getUri();
    _proxyUri = _getProxyUri(versionKey);
    _display = _getDisplay() ?? _uri;
  }

  /// Factory method to create a BibleQuery from a verse reference
  static BibleQuery? fromReference(
    String versionKey, 
    String reference, 
    Map<String, Book> books,
    Map<String, BibleVersion> versions
  ) {
    final book = VerseUtil.book(reference, books);
    final chapter = VerseUtil.chapter(reference, books);
    var first = VerseUtil.first(reference, books);
    var last = VerseUtil.last(reference, books);
    var hasRange = VerseUtil.hasRange(reference, books);
    
    BibleVersion? version = versions[versionKey];
    
    if (version != null && version.site != null && version.books != null &&
        book.key != null && book.key!.isNotEmpty && chapter > 0) {
      return BibleQuery(
        versionKey,
        version,
        book.key!,
        chapter,
        first > 0 ? first : 1,
        last > 0 ? last : hasRange ? 0 : first
      );
    }
    
    return null;
  }

  Future<String> get() async {
    final response = await I<http.Client>()
        .get(!kIsWeb ? _uri : _proxyUri);
    final body = utf8.decode(response.bodyBytes,
        allowMalformed: true); // ignore characters that are encoded incorrectly
    debugPrint('Response status: ${response.statusCode}');
    debugPrint('Response body: ${body.substring(0, min(body.length, 100))}');
    final pattern = RegExp(
        _interpolate(version.site!.pattern, lastPlusOne: true),
        dotAll: true);
    debugPrint(pattern.toString());
    var result = pattern.firstMatch(body)?[0];
    if (result != null) {
      result = HtmlUnescape().convert(result);
      final includeNumbers =
          I<Settings>().getBool(Settings.INCLUDE_NUMBERS) ?? true;
      result = extractText(result, includeNumbers);
      return result;
    }
    return '';
  }

  @visibleForTesting
  String extractText(String text, bool includeNumbers) {
    var result = text;
    final numberReplacements = includeNumbers
        ? version.site!.keepNumbers
        : version.site!.removeNumbers;
    final replacements = {
      ...numberReplacements,
      ...version.site!.removeClutter,
      '<br />': '\n',
    };
    replacements.forEach((key, value) {
      result = result.replaceAll(RegExp(key, dotAll: true), value).trim();
    });
    if (!includeNumbers) {
      return result;
    } else {
      return TextService().wrapDifferences(extractText(text, false), result);
    }
  }

  Uri _getUri() {
    return Uri.parse(_interpolate(version.site!.url));
  }

  Uri? _getDisplay() {
    if (version.site!.display == null || last == 0) return null; // RETURN
    return Uri.parse(_interpolate(version.site!.display!));
  }

  Uri _getProxyUri(String? versionKey) {
    return Uri.parse(
        '$server/${_interpolate(BIBLE_PROXY_PATH, versionKey: versionKey)}');
  }

  String _interpolate(String text,
      {bool lastPlusOne = false, String? versionKey}) {
    final start = first == 0 ? '1' : first;
    final end = last == 0
        ? ''
        : lastPlusOne
            ? last + 1
            : last;
    final values = <String, dynamic>{
      'tag': versionKey ?? version.tag,
      'book': version.books![bookKey]!,
      'chap': chapter,
      'start': start,
      'end': end,
    };
    return text.replaceAllMapped(
      RegExp(r'%\((\w+)\)(\d*)([sd])'),
      (m) {
        final key = m[1]!;
        final pad = m[2]!;
        final type = m[3]!;
        final value = values[key];
        if (value == null) return m[0]!;
        if (type == 'd') {
          final s = value.toString();
          return pad.isNotEmpty ? s.padLeft(int.parse(pad), '0') : s;
        }
        return value.toString();
      },
    );
  }
}
