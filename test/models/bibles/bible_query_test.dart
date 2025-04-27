import 'dart:io';
import 'dart:typed_data';

import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:http/http.dart' as http;
import 'package:remem_me/models/bibles/bible_query.dart';
import 'package:remem_me/models/bibles/bibles.dart';
import 'package:repository/repository.dart';
import 'package:remem_me/services/text_service.dart';

class MockHttpClient extends Mock implements http.Client {}
class MockResponse extends Mock implements http.Response {}
class MockSettings extends Mock implements Settings {}

void main() {
  late MockHttpClient mockClient;
  late MockSettings mockSettings;
  late BibleVersion mockVersion;
  late BibleSite mockSite;

  setUpAll(() {
    registerFallbackValue(Uri());
  });
  
  setUp(() {
    mockClient = MockHttpClient();
    mockSettings = MockSettings();
    
    // Set up Bible site
    mockSite = BibleSite(
      'Test Bible Site',
      'https://example.com/bible/%(book)s/%(chap)d/%(start)d-%(end)d',
      '(<p>|<sup>%(start)d</sup>)(.*?)</p>',
      removeClutter: {'<span.*?>.*</span>': '', '<p>': '', '</p>': ''},
      removeNumbers: {'<sup>\\d+</sup>': ''},
      keepNumbers: {'<sup>': '', '</sup>': ''},
      cors: true,
      display: 'https://example.com/read/%(book)s/%(chap)d/%(start)d-%(end)d',
    );
    
    // Set up Bible version
    mockVersion = BibleVersion(
      'Test Version',
      'TST',
      mockSite,
      {'GEN': 'Genesis', 'EXO': 'Exodus'},
    );
    
    // Initialize Settings
    when(() => mockSettings.getOrDefault(Settings.BIBLE_SERVER))
        .thenReturn('https://api.example.com');
    when(() => mockSettings.getBool(Settings.INCLUDE_NUMBERS))
        .thenReturn(true);
        
    // Replace singleton instance with mock
    I.registerSingleton<Settings>(mockSettings);
    
    // Register mock HTTP client
    if (I.isRegistered<http.Client>()) {
      I.unregister<http.Client>();
    }
    I.registerSingleton<http.Client>(mockClient);
  });
  
  tearDown(() {
    // Clean up registered singletons
    I.unregister<Settings>();
    I.unregister<http.Client>();
  });

  test('BibleQuery constructor initializes URIs correctly', () {
    final query = BibleQuery('TST', mockVersion, 'GEN', 1, 1, 5);
    
    expect(query.uri.toString(), 
           'https://example.com/bible/Genesis/1/1-5');
    expect(query.display.toString(), 
           'https://example.com/read/Genesis/1/1-5');
  });
  
  test('BibleQuery get returns formatted text', () async {
    // Setup mock response
    final mockResponse = MockResponse();
    when(() => mockResponse.statusCode).thenReturn(200);
    
    final responseText = '<p>In the beginning God created the heavens and the earth. '
        '<sup>2</sup> Now the earth was formless and empty.</p>';
    
    // Convert String to Uint8List properly
    when(() => mockResponse.bodyBytes).thenReturn(
      Uint8List.fromList(responseText.codeUnits));
        
    // Set up mock client to return our response
    when(() => mockClient.get(any())).thenAnswer((_) async => mockResponse);
    
    final query = BibleQuery('TST', mockVersion, 'GEN', 1, 1, 2);
    
    // Use the injected mock client for the HTTP request
    final result = await query.get();
    
    expect(result, contains('In the beginning God created'));
    expect(result, contains('[2] Now the earth was formless and empty'));
  });
  
  test('BibleQuery extractText removes HTML and handles verse numbers', () {
    final query = BibleQuery('TST', mockVersion, 'GEN', 1, 1, 5);
    
    final input = '<p><sup>1</sup>First verse<span class="note">note</span>. '
                  '<sup>2</sup>Second verse.</p>';
    
    // With numbers
    when(() => mockSettings.getBool(Settings.INCLUDE_NUMBERS)).thenReturn(true);
    expect(query.extractText(input, true), '[1]First verse. [2]Second verse.');
    
    // Without numbers
    expect(query.extractText(input, false), 'First verse. Second verse.');
  });
}
