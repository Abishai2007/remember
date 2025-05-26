import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/bibles/bibles.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/bible_service.dart';
import 'package:remem_me/services/verse_service.dart';
import 'package:repository/repository.dart';

class MockHttpClient extends Mock implements http.Client {}
class MockResponse extends Mock implements http.Response {}
class MockSettings extends Mock implements Settings {}
class MockCurrentAccount extends Mock implements CurrentAccount {}
class MockVerseService extends Mock implements VerseService {}
class MockL10n extends Mock implements L10n {}
class MockTextUtil extends Mock implements TextUtil {}

void main() {
  late MockHttpClient mockClient;
  late MockSettings mockSettings;
  late MockCurrentAccount mockCurrentAccount;
  late MockVerseService mockVerseService;
  late BibleService bibleService;

  setUpAll(() {
    registerFallbackValue(Uri.parse('https://example.com'));
    registerFallbackValue(const Locale('en'));
  });
  
  setUp(() {
    mockClient = MockHttpClient();
    mockSettings = MockSettings();
    mockCurrentAccount = MockCurrentAccount();
    mockVerseService = MockVerseService();
    
    // Initialize Settings
    when(() => mockSettings.getOrDefault(Settings.BIBLE_SERVER))
        .thenReturn('https://api.example.com');
    when(() => mockSettings.putInt(any(), any()))
        .thenAnswer((_) async {});
    when(() => mockSettings.getInt(any())).thenReturn(0);
        
    // Mock the VerseService
    when(() => mockVerseService.last(any())).thenReturn(5);
    when(() => mockVerseService.hasRange(any())).thenReturn(true);
    
    // Set up the service injector
    I.reset();
    I.registerSingleton<Settings>(mockSettings);
    I.registerSingleton<CurrentAccount>(mockCurrentAccount);
    I.registerSingleton<VerseService>(mockVerseService);
    I.registerSingleton<http.Client>(mockClient);
    
    // Create BibleService instance
    bibleService = BibleService();
  });
  
  test('BibleService initialization loads sites, versions and books', () async {
    // Setup mock response
    final mockResponse = MockResponse();
    when(() => mockResponse.statusCode).thenReturn(200);
    when(() => mockResponse.body).thenReturn('''
    {
      "sites": {
        "example": {
          "name": "Example Bible",
          "url": "https://example.com/bible/%(book)s/%(chap)d/%(start)d-%(end)d",
          "pattern": "pattern: <p>(.*?)</p>",
          "removeClutter": {"<span.*?>": "", "</span>": ""},
          "removeNumbers": {"<sup>\\\\d+</sup>": ""},
          "keepNumbers": {"<sup>(\\\\d+)</sup>": "\\\\1 "},
          "cors": true,
          "display": "https://example.com/read/%(book)s/%(chap)d/%(start)d-%(end)d"
        }
      },
      "versions": {
        "TST": {
          "name": "Test Version",
          "tag": "TST",
          "site": "example",
          "books": "standard"
        }
      },
      "books": {
        "standard": {
          "GEN": "Genesis",
          "EXO": "Exodus"
        }
      }
    }
    ''');
    
    // Set up mock client to return our response for any URL containing the pattern
    when(() => mockClient.get(any(that: predicate((Uri uri) => 
      uri.toString().contains('/patterns/en.json'))))).thenAnswer((_) async => mockResponse);
    
    // Initialize the bible service using the injected mock client
    await bibleService.init(const Locale('en'));
    
    // Verify sites were loaded
    expect(bibleService.sites['example'], isNotNull);
    expect(bibleService.sites['example']!.name, 'Example Bible');
    
    // Verify versions were loaded
    expect(bibleService.versions!['TST'], isNotNull);
    expect(bibleService.versions!['TST']!.name, 'Test Version');
    
    // Verify books were loaded
    expect(bibleService.books['standard'], isNotNull);
    expect(bibleService.books['standard']!['GEN'], 'Genesis');
  });
  
  test('query method returns BibleQuery object for valid reference', () async {
    // Set up test data
    final Map<String, Book> testBooks = {
      'Genesis': Book('GEN', 0, 'Genesis', 'Genesis'),
    };
    
    // Mock BibleService internal state that would normally be loaded by init()
    bibleService.sites = {
      'example': BibleSite(
        'Example Bible',
        'https://example.com/bible/%(book)s/%(chap)d/%(start)d-%(end)d',
        'pattern: <p>(.*?)</p>',
        removeClutter: {'<span.*?>': '', '</span>': ''},
        removeNumbers: {'<sup>\\d+</sup>': ''},
        keepNumbers: {'<sup>(\\d+)</sup>': '\\1 '},
        display: 'https://example.com/read/%(book)s/%(chap)d/%(start)d-%(end)d',
      )
    };
    
    bibleService.versions = {
      'TST': BibleVersion(
        'Test Version',
        'TST',
        bibleService.sites['example'],
        {'GEN': 'Genesis', 'EXO': 'Exodus'},
      )
    };
    
    bibleService.books = {
      'standard': {
        'GEN': 'Genesis',
        'EXO': 'Exodus'
      }
    };
    
    // Test valid query
    final query = bibleService.query('TST', 'Genesis 1:1-5', testBooks);
    
    expect(query, isNotNull);
    expect(query!.bookKey, 'GEN');
    expect(query.chapter, 1);
    expect(query.first, 1);
    expect(query.last, 5);
    
    // Test invalid version
    final invalidQuery = bibleService.query('INVALID', 'Genesis 1:1', testBooks);
    expect(invalidQuery, isNull);
  });
}

