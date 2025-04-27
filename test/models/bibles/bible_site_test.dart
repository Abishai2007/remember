import 'package:flutter_test/flutter_test.dart';
import 'package:remem_me/models/bibles/bible_site.dart';

void main() {
  group('BibleSite', () {
    test('fromJson creates BibleSite correctly with all fields', () {
      final json = {
        'name': 'Test Bible Site',
        'url': 'https://example.com/bible/%(book)s/%(chap)d/%(start)d-%(end)d',
        'pattern': 'pattern: <p>(.*?)</p>',
        'removeClutter': {'<span.*?>': '', '</span>': ''},
        'removeNumbers': {'<sup>\\d+</sup>': ''},
        'keepNumbers': {'<sup>(\\d+)</sup>': '\\1 '},
        'charset': 'utf-8',
        'cors': true,
        'display': 'https://example.com/read/%(book)s/%(chap)d/%(start)d-%(end)d',
      };
      
      final bibleSite = BibleSite.fromJson(json);
      
      expect(bibleSite, isNotNull);
      expect(bibleSite!.name, 'Test Bible Site');
      expect(bibleSite.url, 'https://example.com/bible/%(book)s/%(chap)d/%(start)d-%(end)d');
      expect(bibleSite.pattern, 'pattern: <p>(.*?)</p>');
      expect(bibleSite.removeClutter, {'<span.*?>': '', '</span>': ''});
      expect(bibleSite.removeNumbers, {'<sup>\\d+</sup>': ''});
      expect(bibleSite.keepNumbers, {'<sup>(\\d+)</sup>': '\\1 '});
      expect(bibleSite.charset, 'utf-8');
      expect(bibleSite.cors, true);
      expect(bibleSite.display, 'https://example.com/read/%(book)s/%(chap)d/%(start)d-%(end)d');
    });
    
    test('fromJson creates BibleSite with default values when optional fields are missing', () {
      final json = {
        'name': 'Test Bible Site',
        'url': 'https://example.com/bible/%(book)s/%(chap)d',
        'pattern': 'pattern: <p>(.*?)</p>',
      };
      
      final bibleSite = BibleSite.fromJson(json);
      
      expect(bibleSite, isNotNull);
      expect(bibleSite!.name, 'Test Bible Site');
      expect(bibleSite.url, 'https://example.com/bible/%(book)s/%(chap)d');
      expect(bibleSite.pattern, 'pattern: <p>(.*?)</p>');
      expect(bibleSite.removeClutter, isEmpty);
      expect(bibleSite.removeNumbers, isEmpty);
      expect(bibleSite.keepNumbers, isEmpty);
      expect(bibleSite.charset, 'utf-8');
      expect(bibleSite.cors, true);
      expect(bibleSite.display, isNull);
    });
    
    test('fromJson returns null when required fields are missing', () {
      final json = {
        'name': 'Test Bible Site',
        // url is missing
        'pattern': 'pattern: <p>(.*?)</p>',
      };
      
      final bibleSite = BibleSite.fromJson(json);
      expect(bibleSite, isNull);
    });
  });
}
