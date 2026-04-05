import 'package:flutter_test/flutter_test.dart';
import 'package:remem_me/util/numerals.dart';

void main() {
  group('toHebrew', () {
    test('single digits', () {
      expect(Numerals.toHebrew(1), 'א׳');
      expect(Numerals.toHebrew(2), 'ב׳');
      expect(Numerals.toHebrew(3), 'ג׳');
      expect(Numerals.toHebrew(4), 'ד׳');
      expect(Numerals.toHebrew(5), 'ה׳');
      expect(Numerals.toHebrew(6), 'ו׳');
      expect(Numerals.toHebrew(7), 'ז׳');
      expect(Numerals.toHebrew(8), 'ח׳');
      expect(Numerals.toHebrew(9), 'ט׳');
    });

    test('tens', () {
      expect(Numerals.toHebrew(10), 'י׳');
      expect(Numerals.toHebrew(20), 'כ׳');
      expect(Numerals.toHebrew(30), 'ל׳');
      expect(Numerals.toHebrew(40), 'מ׳');
      expect(Numerals.toHebrew(50), 'נ׳');
      expect(Numerals.toHebrew(60), 'ס׳');
      expect(Numerals.toHebrew(70), 'ע׳');
      expect(Numerals.toHebrew(80), 'פ׳');
      expect(Numerals.toHebrew(90), 'צ׳');
    });

    test('special cases 15 and 16 (avoid divine name)', () {
      expect(Numerals.toHebrew(15), 'ט״ו');
      expect(Numerals.toHebrew(16), 'ט״ז');
    });

    test('compound numbers', () {
      expect(Numerals.toHebrew(11), 'י״א');
      expect(Numerals.toHebrew(23), 'כ״ג');
      expect(Numerals.toHebrew(44), 'מ״ד');
      expect(Numerals.toHebrew(99), 'צ״ט');
    });

    test('hundreds', () {
      expect(Numerals.toHebrew(100), 'ק׳');
      expect(Numerals.toHebrew(200), 'ר׳');
      expect(Numerals.toHebrew(300), 'ש׳');
      expect(Numerals.toHebrew(400), 'ת׳');
    });

    test('hundreds with tens and units', () {
      expect(Numerals.toHebrew(119), 'קי״ט');
      expect(Numerals.toHebrew(150), 'ק״נ');
      expect(Numerals.toHebrew(248), 'רמ״ח');
    });

    test('500+ uses ת prefix', () {
      expect(Numerals.toHebrew(500), 'ת״ק');
      expect(Numerals.toHebrew(600), 'ת״ר');
      expect(Numerals.toHebrew(700), 'ת״ש');
      expect(Numerals.toHebrew(800), 'ת״ת');
    });

    test('zero and negative return empty', () {
      expect(Numerals.toHebrew(0), '');
      expect(Numerals.toHebrew(-1), '');
    });
  });

  group('toInt', () {
    test('Western digits', () {
      expect(Numerals.toInt('1'), 1);
      expect(Numerals.toInt('23'), 23);
      expect(Numerals.toInt('119'), 119);
    });

    test('Hebrew gematria', () {
      expect(Numerals.toInt('א׳'), 1);
      expect(Numerals.toInt('ט׳'), 9);
      expect(Numerals.toInt('י׳'), 10);
      expect(Numerals.toInt('כ״ג'), 23);
      expect(Numerals.toInt('ט״ו'), 15);
      expect(Numerals.toInt('ט״ז'), 16);
      expect(Numerals.toInt('קי״ט'), 119);
      expect(Numerals.toInt('ק״נ'), 150);
    });

    test('Arabic-Indic digits', () {
      expect(Numerals.toInt('١'), 1);
      expect(Numerals.toInt('٢٣'), 23);
      expect(Numerals.toInt('١١٩'), 119);
    });

    test('Hebrew letters without geresh/gershayim are not numbers', () {
      expect(Numerals.toInt('כג'), 0);
      expect(Numerals.toInt('אב'), 0);
    });

    test('empty string returns 0', () {
      expect(Numerals.toInt(''), 0);
    });
  });

  group('toArabicIndic', () {
    test('converts Western to Arabic-Indic', () {
      expect(Numerals.toArabicIndic('0'), '٠');
      expect(Numerals.toArabicIndic('1'), '١');
      expect(Numerals.toArabicIndic('23'), '٢٣');
      expect(Numerals.toArabicIndic('119'), '١١٩');
    });

    test('preserves non-digit characters', () {
      expect(Numerals.toArabicIndic('1:3'), '١:٣');
      expect(Numerals.toArabicIndic('1-3'), '١-٣');
    });
  });

  group('toWestern', () {
    test('Arabic-Indic to Western', () {
      expect(Numerals.toWestern('٢٣'), '23');
      expect(Numerals.toWestern('١١٩'), '119');
    });

    test('Hebrew gematria to Western', () {
      expect(Numerals.toWestern('א׳'), '1');
      expect(Numerals.toWestern('כ״ג'), '23');
      expect(Numerals.toWestern('קי״ט'), '119');
    });

    test('Western passes through', () {
      expect(Numerals.toWestern('23'), '23');
    });

    test('empty string returns empty', () {
      expect(Numerals.toWestern(''), '');
    });
  });

  group('digitPattern', () {
    test('Hebrew pattern matches gematria', () {
      final pattern = RegExp(Numerals.digitPattern('he'));
      expect(pattern.hasMatch('א׳'), isTrue);
      expect(pattern.hasMatch('כ״ג'), isTrue);
      expect(pattern.hasMatch('קי״ט'), isTrue);
      // Should not match bare Hebrew letters without geresh/gershayim
      expect(pattern.hasMatch('כג'), isFalse);
    });

    test('Arabic pattern matches Arabic-Indic digits', () {
      final pattern = RegExp(Numerals.digitPattern('ar'));
      expect(pattern.hasMatch('٢٣'), isTrue);
      expect(pattern.hasMatch('١١٩'), isTrue);
    });

    test('default pattern matches Western digits', () {
      final pattern = RegExp(Numerals.digitPattern('en'));
      expect(pattern.hasMatch('23'), isTrue);
      expect(pattern.hasMatch('119'), isTrue);
    });
  });

  group('roundtrip', () {
    test('toHebrew then toInt roundtrips', () {
      for (var i = 1; i <= 200; i++) {
        expect(Numerals.toInt(Numerals.toHebrew(i)), i,
            reason: 'Failed roundtrip for $i → ${Numerals.toHebrew(i)}');
      }
    });

    test('toArabicIndic then toInt roundtrips', () {
      for (var i = 1; i <= 200; i++) {
        expect(Numerals.toInt(Numerals.toArabicIndic(i.toString())), i);
      }
    });
  });
}
