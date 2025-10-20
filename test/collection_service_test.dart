import 'dart:convert';

import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/models/collections/collections.dart';
import 'package:remem_me/models/metrics/metrics.dart';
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
    registerFallbackValue(MockResponse());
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

  tearDown() {
    CollectionService.resetInstance();
    I.reset(dispose: false);
    if (!I.isRegistered<Settings>()) {
      final mockSettings = MockSettings();
      I.registerSingleton<Settings>(mockSettings);
    }
  }

  test('fetchCollections includes offset parameter in the request', () async {
    Uri? capturedUri;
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

    // Call the method with offset
    await service.fetchCollections(query, offset: testOffset);

    // Verify that offset parameter was included in the request
    expect(capturedUri, isNotNull);
    expect(capturedUri!.queryParameters.containsKey('offset'), isTrue);
    expect(capturedUri!.queryParameters['offset'], testOffset.toString());
    // The limit is always 20 (default) in the service
    expect(capturedUri!.queryParameters['limit'], '20');
  });

  test('fetchCollections correctly parses results from response', () async {
    // Setup mock for this test, using the predefined testJson
    when(() => mockHttpClient.get(any())).thenAnswer((_) => Future.value(mockResponse));

    // Call the method
    final collections = await service.fetchCollections(const Query(), offset: 0);

    // Verify that the results were parsed correctly
    expect(collections, isEmpty); // Based on testJson
  });

  // Test for fetchCollections to ensure it returns the correct structure
  test('fetchCollections returns correct structure', () async {
    // Setup mock for this test, using the predefined testJson
    when(() => mockHttpClient.get(any())).thenAnswer((_) => Future.value(mockResponse));

    final query = const Query(order: CollectionOrder.name);

    // Call fetchCollections and verify it returns the correct structure
    final collections = await service.fetchCollections(query, offset: 0);

    // Verify that the structure is correct
    expect(collections, isEmpty); // Based on testJson which has empty results
  });

  group('getMetadata()', () {
    test('returns empty map for empty deck IDs list', () async {
      final result = await service.getMetadata([]);

      expect(result, isEmpty);
      verifyNever(() => mockHttpClient.post(any()));
    });

    test('fetches metadata for single deck ID', () async {
      final metadataJson = {
        '123': {'modified': 1234567890}
      };
      final testResponse = MockResponse();

      when(() => testResponse.statusCode).thenReturn(200);
      when(() => testResponse.body).thenReturn(json.encode(metadataJson));
      when(() => mockHttpClient.post(
            any(),
            headers: any(named: 'headers'),
            body: any(named: 'body'),
          )).thenAnswer((_) async => testResponse);

      final result = await service.getMetadata([123]);

      expect(result, hasLength(1));
      expect(result['123'], isNotNull);
      expect(result['123']!['modified'], 1234567890);
    });

    test('fetches metadata for multiple deck IDs', () async {
      final metadataJson = {
        '123': {'modified': 1234567890},
        '456': {'modified': 9876543210}
      };
      final testResponse = MockResponse();

      when(() => testResponse.statusCode).thenReturn(200);
      when(() => testResponse.body).thenReturn(json.encode(metadataJson));
      when(() => mockHttpClient.post(
            any(),
            headers: any(named: 'headers'),
            body: any(named: 'body'),
          )).thenAnswer((_) async => testResponse);

      final result = await service.getMetadata([123, 456]);

      expect(result, hasLength(2));
      expect(result['123']!['modified'], 1234567890);
      expect(result['456']!['modified'], 9876543210);
    });

    test('handles nested metadata with future fields', () async {
      final metadataJson = {
        '123': {
          'modified': 1234567890,
          'subscriber_count': 42,
          'future_field': 'some_value'
        }
      };
      final testResponse = MockResponse();

      when(() => testResponse.statusCode).thenReturn(200);
      when(() => testResponse.body).thenReturn(json.encode(metadataJson));
      when(() => mockHttpClient.post(
            any(),
            headers: any(named: 'headers'),
            body: any(named: 'body'),
          )).thenAnswer((_) async => testResponse);

      final result = await service.getMetadata([123]);

      expect(result['123']!['modified'], 1234567890);
      expect(result['123']!['subscriber_count'], 42);
      expect(result['123']!['future_field'], 'some_value');
    });

    test('throws exception if more than 100 deck IDs', () async {
      final tooManyIds = List.generate(101, (i) => i);

      expect(
        () => service.getMetadata(tooManyIds),
        throwsA(isA<Exception>().having(
          (e) => e.toString(),
          'message',
          contains('Max 100 deck IDs allowed'),
        )),
      );
    });

    test('throws FetchException on non-200 status code', () async {
      final testResponse = MockResponse();
      when(() => testResponse.statusCode).thenReturn(404);
      when(() => mockHttpClient.post(
            any(),
            headers: any(named: 'headers'),
            body: any(named: 'body'),
          )).thenAnswer((_) async => testResponse);

      expect(
        () => service.getMetadata([123]),
        throwsA(isA<FetchException>()),
      );
    });

    test('sends correct request body with deck_ids', () async {
      String? capturedBody;
      final testResponse = MockResponse();

      when(() => testResponse.statusCode).thenReturn(200);
      when(() => testResponse.body).thenReturn(json.encode({}));
      when(() => mockHttpClient.post(
            any(),
            headers: any(named: 'headers'),
            body: any(named: 'body'),
          )).thenAnswer((invocation) async {
        capturedBody = invocation.namedArguments[const Symbol('body')] as String?;
        return testResponse;
      });

      await service.getMetadata([123, 456]);

      expect(capturedBody, isNotNull);
      final decodedBody = json.decode(capturedBody!);
      expect(decodedBody['deck_ids'], [123, 456]);
    });

    test('sets correct Content-Type header', () async {
      Map<String, String>? capturedHeaders;
      final testResponse = MockResponse();

      when(() => testResponse.statusCode).thenReturn(200);
      when(() => testResponse.body).thenReturn(json.encode({}));
      when(() => mockHttpClient.post(
            any(),
            headers: any(named: 'headers'),
            body: any(named: 'body'),
          )).thenAnswer((invocation) async {
        capturedHeaders =
            invocation.namedArguments[const Symbol('headers')] as Map<String, String>?;
        return testResponse;
      });

      await service.getMetadata([123]);

      expect(capturedHeaders, isNotNull);
      expect(capturedHeaders!['Content-Type'], 'application/json');
    });
  });

  group('fetchMetrics()', () {
    test('returns empty MetricsResponse for HTTP 204 (no subscribers)', () async {
      final testResponse = MockResponse();

      when(() => testResponse.statusCode).thenReturn(204);
      when(() => mockHttpClient.get(any())).thenAnswer((_) async => testResponse);

      final result = await service.fetchMetrics(123);

      expect(result, isNotNull);
      expect(result!.subscriberCount, 0);
      expect(result.metrics, isNull);
      expect(result.hasUnknownMetrics, false);
    });

    test('returns MetricsResponse for HTTP 200 with metrics', () async {
      final metricsJson = {
        'subscriber_count': 125,
        'metrics': {
          'progress_v1': {
            'percentage': 72.5,
            'words_memorized': 1450,
            'total_words': 2000,
          },
        },
      };
      final testResponse = MockResponse();

      when(() => testResponse.statusCode).thenReturn(200);
      when(() => testResponse.body).thenReturn(json.encode(metricsJson));
      when(() => mockHttpClient.get(any())).thenAnswer((_) async => testResponse);

      final result = await service.fetchMetrics(123);

      expect(result, isNotNull);
      expect(result!.subscriberCount, 125);
      expect(result.metrics, isNotNull);
      expect(result.metrics!.progressV1, isNotNull);
      expect(result.metrics!.progressV1!.percentage, 72.5);
      expect(result.metrics!.progressV1!.wordsMemorized, 1450);
      expect(result.metrics!.progressV1!.totalWords, 2000);
      expect(result.hasUnknownMetrics, false);
    });

    test('detects unknown metrics correctly', () async {
      final metricsJson = {
        'subscriber_count': 125,
        'metrics': {
          'progress_v1': {
            'percentage': 72.5,
            'words_memorized': 1450,
            'total_words': 2000,
          },
          'future_metric_v2': {
            'data': 'value',
          },
        },
      };
      final testResponse = MockResponse();

      when(() => testResponse.statusCode).thenReturn(200);
      when(() => testResponse.body).thenReturn(json.encode(metricsJson));
      when(() => mockHttpClient.get(any())).thenAnswer((_) async => testResponse);

      final result = await service.fetchMetrics(123);

      expect(result, isNotNull);
      expect(result!.hasUnknownMetrics, true);
    });

    test('throws FetchException on non-200/204 status code', () async {
      final testResponse = MockResponse();
      when(() => testResponse.statusCode).thenReturn(404);
      when(() => mockHttpClient.get(any())).thenAnswer((_) async => testResponse);

      expect(
        () => service.fetchMetrics(123),
        throwsA(isA<FetchException>()),
      );
    });

    test('uses correct endpoint URL', () async {
      Uri? capturedUri;
      final testResponse = MockResponse();

      when(() => testResponse.statusCode).thenReturn(204);
      when(() => mockHttpClient.get(any())).thenAnswer((invocation) async {
        capturedUri = invocation.positionalArguments.first as Uri;
        return testResponse;
      });

      await service.fetchMetrics(123);

      expect(capturedUri, isNotNull);
      expect(capturedUri!.path, contains('/v1/collections/123/metrics/'));
    });
  });
}
