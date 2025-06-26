import 'dart:convert';

import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/models/collections/collections.dart';
import 'package:remem_me/services/collection_service.dart';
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
  // Updated testJson to reflect Batch without next/previous cursors
  final testJson = {
    'count': 20, 
    'results': []
  };

  setUpAll(() {
    registerFallbackValue(Uri.parse('https://example.com'));
    final mockSettings = MockSettings();
    I.registerSingleton<Settings>(mockSettings);
  });

  setUp(() {
    mockHttpClient = MockHttpClient();
    mockResponse = MockResponse();

    when(() => mockResponse.statusCode).thenReturn(200);
    when(() => mockResponse.body).thenReturn(json.encode(testJson));

    // Reset the singleton instance and dependency injection container
    CollectionService.resetInstance();
    I.reset(dispose: false);
    final mockSettings = MockSettings();
    I.registerSingleton<Settings>(mockSettings);
    I.registerSingleton<http.Client>(mockHttpClient);
    service = CollectionService();
  });

  tearDown(() {
    I.reset(dispose: false);
    if (!I.isRegistered<Settings>()) {
      final mockSettings = MockSettings();
      I.registerSingleton<Settings>(mockSettings);
    }
  });

  test('fetchCollectionBatch includes limit and offset parameters in the request', () async {
    Uri? capturedUri;
    const testLimit = 10;
    const testOffset = 0;

    when(() => mockHttpClient.get(any())).thenAnswer((invocation) {
      capturedUri = invocation.positionalArguments.first as Uri;
      return Future.value(mockResponse);
    });

    final query = const Query(
      search: null,
      language: 'en',
      importedOnly: false,
      order: CollectionOrder.featured,
    );

    // Call the method with limit and offset
    await service.fetchCollectionBatch(query, limit: testLimit, offset: testOffset);

    // Verify that limit and offset parameters were included in the request
    expect(capturedUri, isNotNull);
    expect(capturedUri!.queryParameters.containsKey('limit'), isTrue);
    expect(capturedUri!.queryParameters['limit'], testLimit.toString());
    expect(capturedUri!.queryParameters.containsKey('offset'), isTrue);
    expect(capturedUri!.queryParameters['offset'], testOffset.toString());
  });

  test('fetchCollectionBatch correctly parses count from response', () async {
    // Setup mock for this test, using the predefined testJson
    when(() => mockHttpClient.get(any())).thenAnswer((_) => Future.value(mockResponse));

    // Call the method
    final batch = await service.fetchCollectionBatch(const Query(), limit: 10, offset: 0);

    // Verify that the count was parsed correctly
    expect(batch.count, testJson['count']);
    expect(batch.results, isEmpty); // Based on testJson
  });

  // Test for fetchCollections to ensure it returns the results from fetchCollectionBatch
  test('fetchCollections returns results from fetchCollectionBatch', () async {
    const testLimit = 15;
    const testOffset = 5;

    // Setup mock for this test, using the predefined testJson
    when(() => mockHttpClient.get(any())).thenAnswer((_) => Future.value(mockResponse));

    final query = const Query(order: CollectionOrder.name);

    // Call fetchCollections and verify it returns the results from the batch
    final collections = await service.fetchCollections(query, limit: testLimit, offset: testOffset);

    // Verify that the collections list matches what we expect from the batch results
    expect(collections, isEmpty); // Based on testJson which has empty results

    // Verify that the HTTP client was called (this should work since we're using the same setup as the first test)
    verify(() => mockHttpClient.get(any())).called(1);
  });

}
