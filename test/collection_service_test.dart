import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:app_core/app_core.dart';
import 'package:remem_me/models/collections/collections.dart';
import 'package:remem_me/services/collection_service.dart';
import 'dart:convert';
import 'package:repository/repository.dart';

class MockHttpClient extends Mock implements http.Client {}

class MockResponse extends Mock implements http.Response {}

class MockUri extends Mock implements Uri {}

class MockSettings extends Mock implements Settings {
  @override
  String? get(String key) {
    if (key == Settings.RPL_SERVER) {
      return 'https://api.example.com';
    }
    return null;
  }
}

void main() {
  late CollectionService service;
  late MockHttpClient mockHttpClient;
  late MockResponse mockResponse;
  final testJson = {
    'count': 20,
    'next': 'https://example.com/api?cursor=next_cursor',
    'previous': null,
    'results': []
  };

  setUpAll(() {
    // Register fallback value for Uri to fix 'any()' matcher issues
    registerFallbackValue(Uri.parse('https://example.com'));

    // Register Settings mock in the dependency injection container
    final mockSettings = MockSettings();
    I.registerSingleton<Settings>(mockSettings);
  });

  setUp(() {
    mockHttpClient = MockHttpClient();
    mockResponse = MockResponse();

    // Setup the mock response
    when(() => mockResponse.statusCode).thenReturn(200);
    when(() => mockResponse.body).thenReturn(json.encode(testJson));

    // Register the mock HttpClient
    I.registerSingleton<http.Client>(mockHttpClient);

    // Create service with our mock
    service = CollectionService();
  });

  tearDown(() {
    // Reset GetIt but re-register Settings for the next test
    I.reset(dispose: false);
    // Re-register Settings to keep it available for all tests
    if (!I.isRegistered<Settings>()) {
      final mockSettings = MockSettings();
      I.registerSingleton<Settings>(mockSettings);
    }
  });

  test('fetchCollectionBatch always includes cursor parameter even on initial request', () async {
    // Capture the actual URI being constructed to verify it includes a cursor parameter
    Uri? capturedUri;

    // Setup mock to capture the URI and return our mock response
    when(() => mockHttpClient.get(any())).thenAnswer((invocation) {
      capturedUri = invocation.positionalArguments.first as Uri;
      return Future.value(mockResponse);
    });

    // Call the method without providing a cursor (initial request)
    final query = const Query(
      search: null,
      language: 'en',
      importedOnly: false,
      order: CollectionOrder.featured,
    );

    await service.fetchCollectionBatch(query);

    // Verify that the cursor parameter was included in the request
    expect(capturedUri, isNotNull);
    expect(capturedUri!.queryParameters.containsKey('cursor'), isTrue);

    // Also verify that the cursor parameter is included even when null is explicitly passed
    capturedUri = null;
    await service.fetchCollectionBatch(query, cursor: null);

    expect(capturedUri, isNotNull);
    expect(capturedUri!.queryParameters.containsKey('cursor'), isTrue);
  });

  test('fetchCollectionBatch properly extracts next and previous cursors', () async {
    // Setup mock for this test
    when(() => mockHttpClient.get(any())).thenAnswer((_) => Future.value(mockResponse));

    // Call the method
    final batch = await service.fetchCollectionBatch(const Query());

    // Verify that the next cursor was extracted correctly
    expect(batch.next, 'https://example.com/api?cursor=next_cursor');

    // Verify that the null previous cursor is handled correctly
    expect(batch.previous, null);
  });
}
