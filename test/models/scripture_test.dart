import 'dart:ui';

import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/blocs/current_account/current_account.dart';
import 'package:remem_me/models/scripture.dart';

class MockCurrentAccount extends Mock implements CurrentAccount {
  final Locale _langRef;

  MockCurrentAccount({Locale langRef = const Locale('en')}) : _langRef = langRef;

  @override
  Locale get langRef => _langRef;
}

void main() {
  group('Scripture - BibleBooster parser', () {
    tearDown(() => I.reset());

    group('with English reference language (colon separator)', () {
      setUp(() {
        I.registerSingleton<CurrentAccount>(MockCurrentAccount(langRef: const Locale('en')));
      });

      test('parses German text with verse range', () {
        final data = '''Sacharja 3
Die vierte Schauung
[1] Verse text [2] More text

https://www.die-bibel.de/mobileRedirectBible/ZB/ZEC.3.1-ZEC.3.2''';

        final scripture = Scripture(data);

        expect(scripture.reference, 'Sacharja 3:1-2');
        expect(scripture.source, 'ZB');
        expect(scripture.passage, contains('[1]'));
        expect(scripture.passage, isNot(contains('Sacharja 3')));
      });

      test('parses French text with verse range', () {
        final data = '''Zacharie 3
Quatrième vision
[1] Verse text [2] More text

https://lire.la-bible.net/mobileRedirectBible/NFC/ZEC.3.1-ZEC.3.2''';

        final scripture = Scripture(data);

        expect(scripture.reference, 'Zacharie 3:1-2');
        expect(scripture.source, 'NFC');
      });

      test('parses single verse reference', () {
        final data = '''Genesis 1
[1] In the beginning

https://example.com/mobileRedirectBible/ESV/GEN.1.1''';

        final scripture = Scripture(data);

        expect(scripture.reference, 'Genesis 1:1');
      });

      test('handles same start and end verse', () {
        final data = '''Genesis 1
[1] In the beginning

https://example.com/mobileRedirectBible/ESV/GEN.1.1-GEN.1.1''';

        final scripture = Scripture(data);

        expect(scripture.reference, 'Genesis 1:1');
      });

      test('extracts passage without first line and preserves line breaks', () {
        final data = '''Book Chapter
Section Title
[1] Actual verse text

https://example.com/mobileRedirectBible/VER/GEN.1.1''';

        final scripture = Scripture(data);

        expect(scripture.passage, 'Section Title\n[1] Actual verse text');
      });
    });

    group('with German reference language (comma separator)', () {
      setUp(() {
        I.registerSingleton<CurrentAccount>(MockCurrentAccount(langRef: const Locale('de')));
      });

      test('uses comma separator for German', () {
        final data = '''Sacharja 3
[1] Verse text [2] More text

https://www.die-bibel.de/mobileRedirectBible/ZB/ZEC.3.1-ZEC.3.2''';

        final scripture = Scripture(data);

        expect(scripture.reference, 'Sacharja 3,1-2');
      });

      test('uses comma separator for single verse', () {
        final data = '''1. Mose 1
[1] Am Anfang

https://www.die-bibel.de/mobileRedirectBible/LU17/GEN.1.1''';

        final scripture = Scripture(data);

        expect(scripture.reference, '1. Mose 1,1');
      });
    });

    group('with French reference language (period separator)', () {
      setUp(() {
        I.registerSingleton<CurrentAccount>(MockCurrentAccount(langRef: const Locale('fr')));
      });

      test('uses period separator for French', () {
        final data = '''Zacharie 3
[1] Verse text [2] More text

https://lire.la-bible.net/mobileRedirectBible/NFC/ZEC.3.1-ZEC.3.2''';

        final scripture = Scripture(data);

        expect(scripture.reference, 'Zacharie 3.1-2');
      });
    });

    group('with Spanish reference language (colon separator)', () {
      setUp(() {
        I.registerSingleton<CurrentAccount>(MockCurrentAccount(langRef: const Locale('es')));
      });

      test('uses colon separator for Spanish', () {
        final data = '''Zacarías 3
[1] Texto del versículo

https://example.com/mobileRedirectBible/RV09/ZEC.3.1''';

        final scripture = Scripture(data);

        expect(scripture.reference, 'Zacarías 3:1');
      });
    });
  });

  group('Scripture - ArabicBible parser', () {
    const multiVerseData = '''يوحنا الأولى ٣ : ١٦ - ١٨
١٦ بهذا قد عَرَفنا المَحَبَّةَ: أنَّ ذاكَ وضَعَ نَفسَهُ لأجلِنا، فنَحنُ يَنبَغي لنا أنْ نَضَعَ نُفوسنا لأجلِ الإخوَةِ. ١٧ وأمّا مَنْ كانَ لهُ مَعيشَةُ العالَمِ. ١٨ يا أولادي
https://Arabic.Bible/Read/AVD/1JN.3.16-18''';

    test('extracts reference from first line', () {
      final scripture = Scripture(multiVerseData);
      expect(scripture.reference, 'يوحنا الأولى ٣ : ١٦ - ١٨');
    });

    test('extracts source from URL', () {
      final scripture = Scripture(multiVerseData);
      expect(scripture.source, 'AVD');
    });

    test('wraps inline Arabic-Indic verse numbers in brackets, preserving surrounding text', () {
      final scripture = Scripture(multiVerseData);
      final passage = scripture.passage!;
      // First verse number bracketed at start of passage (not preceded by raw reference line)
      expect(passage, startsWith('[١٦]'));
      // Mid-passage: surrounding punctuation and spaces preserved
      expect(passage, contains('. [١٧] '));
      expect(passage, contains('. [١٨] '));
      // No bare mid-passage verse numbers remain
      expect(passage, isNot(matches(r' ١٧ ')));
      expect(passage, isNot(matches(r' ١٨ ')));
    });

    test('single verse passes through without inline number wrapping', () {
      const data = '''يوحنا ٣
هكَذا أحَبَّ اللهُ العالَمَ
https://Arabic.Bible/Read/AVD/JHN.3.16''';

      final scripture = Scripture(data);
      expect(scripture.passage, 'هكَذا أحَبَّ اللهُ العالَمَ');
    });
  });
}
