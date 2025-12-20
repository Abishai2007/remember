import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:app_core/app_core.dart';
import 'package:repository/repository.dart';

class MockAuthService extends Mock implements AuthService {}

class MockSettings extends Mock implements Settings {
  @override
  int get deviceId => 1;
}

/// Concrete implementation of EntitiesRepositoryHttp for testing
/// Uses a custom constructor to allow injecting mock AuthService
class TestEntityRepository extends EntitiesRepositoryHttp<TagEntity> {
  TestEntityRepository._(super.path);

  /// Factory that creates repository with injected mock AuthService
  static TestEntityRepository withMockAuth(MockAuthService mockAuth) {
    // Register mock before construction
    I.registerSingleton<AuthService>(mockAuth);
    final repo = TestEntityRepository._('/test');
    return repo;
  }

  @override
  TagEntity parseItem(Map<String, dynamic>? json) {
    if (json == null) throw ArgumentError('json cannot be null');
    return TagEntity(
      json['text'] as String,
      id: json['id'] as int,
      modified: json['modified'] as int,
      accountId: json['accountId'] as int,
    );
  }

  @override
  TagEntity stamp(TagEntity entity) => entity;

  @override
  List<TagEntity> stampAll(List<TagEntity> entities) => entities;
}

void main() {
  late MockAuthService mockAuthService;
  late TestEntityRepository repository;

  setUp(() async {
    // Ensure clean state
    await I.reset();

    // Register Settings mock needed for TagEntity creation
    I.registerSingleton<Settings>(MockSettings());

    mockAuthService = MockAuthService();
    repository = TestEntityRepository.withMockAuth(mockAuthService);
  });

  tearDown(() async {
    await I.reset();
  });

  group('EntitiesRepositoryHttp', () {
    group('read()', () {
      test('returns entity when found', () async {
        when(() => mockAuthService.call(any())).thenAnswer((_) async {
          return http.Response(
            '{"id": 1, "text": "Test Tag", "modified": 0, "accountId": 1}',
            200,
          );
        });

        final result = await repository.read(1);

        expect(result, isNotNull);
        expect(result!.id, 1);
        expect(result.text, 'Test Tag');
      });

      test('returns null when NotFoundException is thrown (404)', () async {
        when(() => mockAuthService.call(any()))
            .thenThrow(NotFoundException('Entity'));

        final result = await repository.read(999);

        expect(result, isNull);
      });

      test('propagates other exceptions', () async {
        when(() => mockAuthService.call(any()))
            .thenThrow(MessageException({'messages': ['Server error']}));

        expect(
          () => repository.read(1),
          throwsA(isA<MessageException>()),
        );
      });
    });
  });
}
