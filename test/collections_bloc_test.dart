import 'package:app_core/app_core.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/collections/collections.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/collection_service.dart';
import 'package:repository/repository.dart';

class MockSettings extends Mock implements Settings {}

class MockReplicationBloc extends Mock implements ReplicationBloc {}

class MockConnectivityCubit extends Mock implements ConnectivityCubit {}

class MockCurrentAccount extends Mock implements CurrentAccount {}

class MockCollectionService extends Mock implements CollectionService {}

class MockMessageService extends Mock implements MessageService {}

void main() {
  late MockCollectionService service;
  late MockCurrentAccount currentAccount;

  setUpAll(() {
    registerFallbackValue(const Query());
    TestWidgetsFlutterBinding.ensureInitialized();
    final settings = MockSettings();
    when(() => settings.deviceId).thenReturn(0);
    I.registerSingleton<Settings>(settings);
    currentAccount = MockCurrentAccount();
    when(() => currentAccount.selected()).thenAnswer((invocation) =>
        Stream.fromIterable(
            [Account.fromEntity(AccountEntity('test', id: 1))]));
    when(() => currentAccount.id).thenReturn(-1);
    I.registerSingleton<CurrentAccount>(currentAccount);
  });

  group('bloc functionality', () {
    setUp(() {
      service = MockCollectionService();
      when(() => service.fetchCollections(any()))
          .thenAnswer((_) => Future.value([]));
      when(() => service.hasReachedMax(any())).thenReturn(false);
      I.registerSingleton<CollectionService>(service);
    });

    tearDown(() {
      I.reset();
    });

    blocTest<CollectionsBloc, CollectionsState>(
      'emits [CollectionsState(fetchStatus: Status.done)] on empty initiation',
      build: () => CollectionsBloc(),
      act: (bloc) => bloc.add(CollectionsInitiated(const Query())),
      wait: const Duration(milliseconds: 500), // wait for debounce
      expect: () => [
        const CollectionsState(fetchStatus: Status.active),
        const CollectionsState(fetchStatus: Status.done),
      ],
    );

    blocTest<CollectionsBloc, CollectionsState>(
      'search sets searchbar to visible',
      build: () => CollectionsBloc(),
      act: (bloc) => bloc.add(CollectionsInitiated(
        const Query(search: 'search'),
      )),
      wait: const Duration(milliseconds: 500), // wait for debounce
      expect: () => [
        const CollectionsState(
            query: Query(search: 'search'), fetchStatus: Status.active),
        const CollectionsState(
            query: Query(search: 'search'), fetchStatus: Status.done),
      ],
    );

    blocTest<CollectionsBloc, CollectionsState>(
      'closing search sets searchbar to invisible',
      build: () => CollectionsBloc(
          initialState: const CollectionsState(query: Query(search: 'search'))),
      act: (bloc) {
        bloc.add(CollectionsInitiated(const Query(search: null)));
      },
      wait: const Duration(milliseconds: 500), // wait for debounce
      expect: () => [
        const CollectionsState(
            query: Query(search: null), fetchStatus: Status.active),
        const CollectionsState(
            query: Query(search: null), fetchStatus: Status.done),
      ],
    );
  });

  group('retry on reconnection when broken', () {
    late MockCollectionService service;
    late MockReplicationBloc replicationBloc;
    late MockConnectivityCubit connectivityCubit;

    setUp(() {
      service = MockCollectionService();
      when(() => service.fetchCollections(any()))
          .thenAnswer((_) => Future.value([]));
      when(() => service.hasReachedMax(any())).thenReturn(false);
      replicationBloc = MockReplicationBloc();
      connectivityCubit = MockConnectivityCubit();
      when(() => connectivityCubit.stream).thenAnswer((_) =>
          Stream.fromIterable(
              [ConnectivityResult.mobile, ConnectivityResult.wifi]));
      I.registerSingleton<CollectionService>(service);
      I.registerSingleton<ReplicationBloc>(replicationBloc);
      I.registerSingleton<ConnectivityCubit>(connectivityCubit);
    });

    tearDown(() {
      I.reset();
    });

    blocTest<CollectionsBloc, CollectionsState>(
      'emits Status.done on reconnection',
      build: () => CollectionsBloc(
        initialState: const CollectionsState(fetchStatus: Status.broken),
      ),
      wait: const Duration(milliseconds: 1000), // wait for debounce
      expect: () => [
        const CollectionsState(fetchStatus: Status.active),
        const CollectionsState(fetchStatus: Status.done, hasReachedMax: true),
      ],
    );

    blocTest<CollectionsBloc, CollectionsState>(
        'does not retry if not broken',
      build: () => CollectionsBloc(
        initialState: const CollectionsState(fetchStatus: Status.none),
      ),
      wait: const Duration(milliseconds: 500), // wait for debounce
      expect: () => [],
    );
  });
}
