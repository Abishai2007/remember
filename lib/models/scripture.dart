import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';
import 'package:remem_me/services/text_service.dart';
import 'package:remem_me/services/verse_service.dart';

class Scripture {
  static final _log = Logger('SharedVerse');

  String? reference;
  String? source;
  String? passage;

  Scripture(String data) {
    try {
      // Split text from URL: try \n\n first, fall back to \n.
      // Validate the split produces a URL to avoid mis-splitting on
      // \n\n within multi-paragraph passages (e.g., iOS YouVersion).
      String? text;
      var url = data;
      var i = data.lastIndexOf('\n\n');
      if (i > -1 && data.substring(i + 2).trimLeft().startsWith('http')) {
        text = data.substring(0, i);
        url = data.substring(i + 2).trim();
      } else {
        i = data.lastIndexOf('\n');
        if (i > -1 && data.substring(i + 1).trimLeft().startsWith('http')) {
          text = data.substring(0, i);
          url = data.substring(i + 1).trim();
        }
      }
      if (url.contains('//bible.com/')) {
        _parseYouVersion(text, url);
      } else if (url.contains('//olivetree.com/')) {
        _parseOliveTree(text, url);
      } else if (data.contains('//bibleis.app.link/')) {
        _parseBibleIs(data);
      } else if (url.contains('https://ref.ly/')) {
        _parseLogos(text, url);
      } else if (url.contains('/mobileRedirectBible/')) {
        _parseBibleBooster(text, url);
      } else if (url.contains('//Arabic.Bible/')) {
        _parseArabicBible(text, url);
      } else {
        passage = data;
      }
    } catch (e) {
      _log.warning(e.toString());
      passage = data;
    }
    _log.fine(toString());
  }

  // Ein Lied von David. Der Herr ist mein Hirte, nichts wird mir fehlen. Er weidet mich auf saftigen Wiesen und führt mich zu frischen Quellen. Er gibt mir neue Kraft. Er leitet mich auf sicheren Wegen und macht seinem Namen damit alle Ehre. Auch wenn es durch dunkle Täler geht, fürchte ich kein Unglück, denn du, Herr, bist bei mir. Dein Hirtenstab gibt mir Schutz und Trost. Du lädst mich ein und deckst mir den Tisch vor den Augen meiner Feinde. Du begrüßt mich wie ein Hausherr seinen Gast und füllst meinen Becher bis zum Rand. Deine Güte und Liebe begleiten mich Tag für Tag; in deinem Haus darf ich bleiben mein Leben lang.
  // Psalm 23:1‭-‬6 HFA
  //
  // https://bible.com/bible/73/psa.23.1-6.HFA

  // „Little by little I will drive them out before you, until you have increased enough to take possession of the land.“
  // ‭‭Exodus‬ ‭23‬:‭30‬ ‭NIV‬‬
  // https://bible.com/bible/111/exo.23.30.NIV
  void _parseYouVersion(String? text, String url) {
    _log.fine('$runtimeType._parseYouVersion');
    if (text != null) {
      String contentData;
      String metaData;
      var segments = text.split(RegExp(r'\s*\n\s*'));
      if (segments[0].startsWith(RegExp(r'([“„\[])'))) {
        contentData = segments[0];
        metaData = segments[1];
      } else {
        contentData = segments[1];
        metaData = segments[0];
      }
      metaData = metaData.replaceAll(RegExp(r'[\u202D,\u202C]'), '');
      passage = contentData.replaceAll(RegExp(r'(^[“„]|[”“]$)', unicode: true), '');
      final i = metaData.lastIndexOf(' ');
      reference = metaData.substring(0, i);
      source = metaData.substring(i + 1).toUpperCase();
    } else {
      final i = url.lastIndexOf('.');
      reference = RegExp(r'(?<=https://bible\.com/bible/\d+/)\S+')
          .firstMatch(url.substring(0, i))
          ?.group(0);
      if (reference != null) {
        reference = VerseService().formattedReference(reference!);
      }
      source = url.substring(i + 1).toUpperCase();
    }
  }

  // Psalmen 23:1-2 (ESV) " The LORD Is My Shepherd
  // A PSALM OF DAVID.
  // ​1 The LORD is my shepherd; I shall not want.
  // 2 He makes me lie down in green pastures.
  // He leads me beside still waters.
  // "
  //
  // Sent from Bible Study (http://olivetree.com/b3/Ps.23.1-2.ESV)
  void _parseOliveTree(String? text, String url) {
    final i = url.lastIndexOf('.');
    source = url.substring(i + 1);
    if(!kIsWeb && Platform.isIOS) source = source?.toUpperCase();
    if(text != null) {
      var segments = text.split('"');
      passage = segments[1].trim();
      if (segments[0].contains('(')) {
        source = RegExp(r'(?<=\().*(?=\))').firstMatch(segments[0])?.group(0)?.trim();
        reference =
            RegExp(r'.*(?=\()').firstMatch(segments[0])?.group(0)?.trim();
      } else {
        reference = segments[0].trim();
      }
    } else {
      reference = RegExp(r'(?<=//olivetree\.com/b2/)\S+')
          .firstMatch(url.substring(0, i))
          ?.group(0);
      if (reference != null) {
        reference = VerseService().formattedReference(reference!);
      }
    }
  }

  // Yesu Krisita Kibaru Duman min sɛbɛnna MATIYU fɛ 5:3-4
  //
  // «Minnu y'a dɔn ko u ye faantanw ye
  //   Ala ta fan fɛ, olu ye dubadenw ye,
  //   katuguni sankolo masaya ye u ta ye. «Minnu dusu kasilen don, olu ye dubadenw ye,
  //   katuguni u dusuw na saalo.
  //
  // https://bibleis.app.link/ojCwvBheusb - Freier Zugang zur Bibel in Video, Audio und Text in 1652 Sprachen:
  void _parseBibleIs(String data) {
    final segments = data.split('\n\n');
    passage = segments[1];
    reference = segments[0];
  }

  // “All things came into being through him, and apart from him not one thing came into being that has come into being. In him was life, and the life was the light of humanity.”
  //
  // https://ref.ly/Jn1.3-4 via the Faithlife Study Bible Android app.

  // "This one was in the beginning with God.",https://ref.ly/Jn1.2;leb
  void _parseLogos(String? text, String url) {
    _log.fine('$runtimeType._parseLogos');
    passage = text != null
        ? text.replaceAll(RegExp(r'(^["“]|[”"]$)', unicode: true), '')
        : '';
    final i = !kIsWeb && Platform.isIOS ? url.lastIndexOf(';') : url.indexOf(' ');
    reference = RegExp(r'(?<=https://ref\.ly/)\S+')
        .firstMatch(url.substring(0, i))
        ?.group(0);
    if (reference != null) {
      reference = VerseService().formattedReference(reference!);
    }
    source = url.substring(i + 1);
    if(!kIsWeb && Platform.isIOS) source = source?.toUpperCase();
  }

  // Sacharja 3
  // Die vierte Schauung. Jehoschua, der Hohe Priester
  // [1] Und er liess mich Jehoschua... [2] Und der Herr sprach zum Satan:
  //
  // https://www.die-bibel.de/mobileRedirectBible/ZB/ZEC.3.1-ZEC.3.2
  void _parseBibleBooster(String? text, String url) {
    _log.fine('$runtimeType._parseBibleBooster');

    // Extract translation from URL
    final urlMatch = RegExp(r'/mobileRedirectBible/(\w+)/(.+)$').firstMatch(url);
    if (urlMatch != null) {
      source = urlMatch.group(1)?.toUpperCase();
    }

    if (text != null) {
      final lines = text.split('\n').where((l) => l.trim().isNotEmpty).toList();
      if (lines.isNotEmpty) {
        // First line is localized book + chapter (e.g., "Sacharja 3")
        final bookChapter = lines[0].trim();

        // Extract verse range from URL (e.g., "ZEC.3.1-ZEC.3.2" → "1-2")
        final rawRef = urlMatch?.group(2);
        if (rawRef != null) {
          // Pattern: BOOK.CHAPTER.VERSE or BOOK.CHAPTER.VERSE-BOOK.CHAPTER.VERSE
          final verseMatch = RegExp(r'\.(\d+)(?:-\w+\.\d+\.(\d+))?$').firstMatch(rawRef);
          if (verseMatch != null) {
            final sep = TextService().chapterVerseSeparator;
            final startVerse = verseMatch.group(1);
            final endVerse = verseMatch.group(2);
            if (endVerse != null && startVerse != endVerse) {
              reference = '$bookChapter$sep$startVerse-$endVerse';
            } else {
              reference = '$bookChapter$sep$startVerse';
            }
          } else {
            reference = bookChapter;
          }
        } else {
          reference = bookChapter;
        }

        // Passage: everything except first line, preserve line breaks
        if (lines.length >= 2) {
          passage = lines.skip(1).join('\n').trim();
        }
      }
    } else {
      // Fallback: URL-only, use formattedReference
      final rawRef = urlMatch?.group(2);
      if (rawRef != null) {
        reference = VerseService().formattedReference(rawRef);
      }
    }
  }

  // يوحنا الأولى ٣ : ١٦ - ١٨
  // ١٦ بهذا قد عَرَفنا المَحَبَّةَ...
  //
  // https://Arabic.Bible/Read/AVD/1JN.3.16-18
  void _parseArabicBible(String? text, String url) {
    _log.fine('$runtimeType._parseArabicBible');

    final urlMatch = RegExp(r'/Read/(\w+)/').firstMatch(url);
    source = urlMatch?.group(1)?.toUpperCase();

    if (text != null) {
      final lines =
          text.split('\n').where((l) => l.trim().isNotEmpty).toList();
      if (lines.isNotEmpty) {
        reference = lines[0].trim();
        if (lines.length >= 2) {
          passage = lines.skip(1).join('\n').trim();
          passage = passage?.replaceAllMapped(
            RegExp(r'(^| )([٠-٩]+)(?= )', multiLine: true),
            (m) => '${m.group(1)}[${m.group(2)}]',
          );
        }
      }
    }
  }

  @override
  String toString() {
    return 'SharedVerse { reference: $reference, source: $source, passage: $passage }';
  }
}
