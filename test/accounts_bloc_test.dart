import 'package:app_core/app_core.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:repository/repository.dart';
import 'package:rxdart/rxdart.dart';

class MockSettings extends Mock implements Settings {}
class MockCurrentAccount extends Mock implements CurrentAccount {
  @override
  Future<void> setEntity(AccountEntity? entity) async {
    // Return a Future<void> to fix the "type 'Null' is not a subtype of type 'Future<void>'" error
    return Future.value();
  }
}

class MockAuthBloc extends Mock implements AuthBloc {}
class MockUndoBloc extends Mock implements UndoBloc {}
class MockOrderedVersesDueBloc extends Mock implements OrderedVersesDueBloc {}
class MockReplicationBloc extends Mock implements ReplicationBloc {}
class MockConnectivityCubit extends Mock implements ConnectivityCubit {}
class MockAccountsRepository extends Mock implements AccountsRepository {}
class MockSubscriptionUpdatesBloc extends Mock implements SubscriptionUpdatesBloc {}
class FakeReplicationEvent extends Fake implements ReplicationEvent {}

void main() {
  group('AccountsBloc', () {
    late AccountsBloc accountsBloc;
    late List<AccountEntity> testAccounts;
    late MockAuthBloc authBloc;
    late MockReplicationBloc replicationBloc;

    setUpAll(() {
      TestWidgetsFlutterBinding.ensureInitialized();
      registerFallbackValue(FakeReplicationEvent());

      authBloc = MockAuthBloc();
      when(() => authBloc.stream).thenAnswer((_) => NeverStream());
      I.registerSingleton<AuthBloc>(authBloc);

      final orderedVersesDueBloc = MockOrderedVersesDueBloc();
      when(() => orderedVersesDueBloc.stream).thenAnswer((_) => Stream.fromIterable([OrderFailure()]));
      when(() => orderedVersesDueBloc.completed).thenReturn((_) => true);
      I.registerSingleton<OrderedVersesDueBloc>(orderedVersesDueBloc);

      replicationBloc = MockReplicationBloc();
      when(() => replicationBloc.stream).thenAnswer((_) => NeverStream());
      when(() => replicationBloc.state).thenReturn(ReplicationInitial());
      I.registerSingleton<ReplicationBloc>(replicationBloc);

      final connectivityCubit = MockConnectivityCubit();
      when(() => connectivityCubit.stream).thenAnswer((_) => NeverStream());
      I.registerSingleton<ConnectivityCubit>(connectivityCubit);

      // final currentAccount = MockCurrentAccount();
      final settings = MockSettings();
      when(() => settings.deviceId).thenReturn(0);
      when(() => settings.put(captureAny(), captureAny())).thenAnswer((_) async {});
      I.registerSingleton<Settings>(settings);


      final currentAccount = MockCurrentAccount();
      when(() => currentAccount.selected()).thenAnswer((_) => NeverStream());
      when(() => currentAccount.dailyGoal).thenReturn(0);
      when(() => currentAccount.id).thenReturn(0);
      I.registerSingleton<CurrentAccount>(currentAccount);

      final subscriptionUpdatesBloc = MockSubscriptionUpdatesBloc();
      when(() => subscriptionUpdatesBloc.stream).thenAnswer((_) => NeverStream());
      when(() => subscriptionUpdatesBloc.state).thenReturn(const SubscriptionUpdatesInitial());
      I.registerSingleton<SubscriptionUpdatesBloc>(subscriptionUpdatesBloc);

      //di.registerSingleton<CurrentAccount>(CurrentAccount());
      I.registerSingleton<EntitiesRepository<AccountEntity>>(
          MockAccountsRepository());
      I.registerSingleton<UndoBloc>(MockUndoBloc());
      testAccounts = [
        AccountEntity('acc1', id: 1, modified: 0),
      ];
    });

    setUp(() {
      accountsBloc = AccountsBloc(EntitiesLoadSuccess(testAccounts));
    });

    blocTest<AccountsBloc, EntitiesState<AccountEntity>>(
      'emits [EntitiesLoadSuccess()] when account is added',
      build: () => accountsBloc,
      act: (bloc) => bloc.add(EntitiesAdded(
          [AccountEntity('acc2', id: 2, modified: 0)],
          persist: false)),
      expect: () => [
        EntitiesLoadSuccess(
          [
            AccountEntity('acc1', id: 1, modified: 0),
            AccountEntity('acc2', id: 2, modified: 0)
          ],
        ),
      ],
    );

    blocTest<AccountsBloc, EntitiesState<AccountEntity>>(
      'ignores when identical account is added',
      build: () => accountsBloc,
      act: (bloc) => bloc.add(EntitiesAdded(
          [AccountEntity('acc1', id: 1, modified: 0)],
          persist: false)),
      expect: () => [
        EntitiesLoadSuccess(
          [
            AccountEntity('acc1', id: 1, modified: 0),
          ],
        ),
      ],
    );

    blocTest<AccountsBloc, EntitiesState<AccountEntity>>(
      'emits InitialEntitiesState when auth changes to NoAuth',
      build: () => accountsBloc,
      act: (bloc) {
        when(() => authBloc.stream).thenAnswer((_) => Stream.value(const NoAuth()));
        bloc.subscribeToAuthChange();
      },
      expect: () => [
        const InitialEntitiesState<AccountEntity>(),
      ],
    );

    blocTest<AccountsBloc, EntitiesState<AccountEntity>>(
      'clears account defaultSource to empty string when source is removed',
      build: () => accountsBloc,
      seed: () => EntitiesLoadSuccess<AccountEntity>([
        AccountEntity('acc1', id: 1, modified: 0, defaultSource: 'NRSV')
      ]),
      act: (bloc) => bloc.add(EntitiesUpdated(
          [AccountEntity('acc1', id: 1, modified: 0, defaultSource: "")],
          persist: false)),
      expect: () => [
        EntitiesLoadSuccess<AccountEntity>(
          [AccountEntity('acc1', id: 1, modified: 0, defaultSource: "")],
        ),
      ],
    );

    blocTest<AccountsBloc, EntitiesState<AccountEntity>>(
      'updates account defaultSource from null to empty string',
      build: () => accountsBloc,
      seed: () => EntitiesLoadSuccess<AccountEntity>([
        AccountEntity('acc1', id: 1, modified: 0, defaultSource: null)
      ]),
      act: (bloc) => bloc.add(EntitiesUpdated(
          [AccountEntity('acc1', id: 1, modified: 0, defaultSource: "")],
          persist: false)),
      expect: () => [
        EntitiesLoadSuccess<AccountEntity>(
          [AccountEntity('acc1', id: 1, modified: 0, defaultSource: "")],
        ),
      ],
    );

    blocTest<AccountsBloc, EntitiesState<AccountEntity>>(
      'updates account defaultSource from empty string to new source',
      build: () => accountsBloc,
      seed: () => EntitiesLoadSuccess<AccountEntity>([
        AccountEntity('acc1', id: 1, modified: 0, defaultSource: "")
      ]),
      act: (bloc) => bloc.add(EntitiesUpdated(
          [AccountEntity('acc1', id: 1, modified: 0, defaultSource: "NRSV")],
          persist: false)),
      expect: () => [
        EntitiesLoadSuccess<AccountEntity>(
          [AccountEntity('acc1', id: 1, modified: 0, defaultSource: "NRSV")],
        ),
      ],
    );

    group('replication guard', () {
      blocTest<AccountsBloc, EntitiesState<AccountEntity>>(
        'does not dispatch RplStarted when ReplicationInProgress',
        setUp: () {
          when(() => replicationBloc.state).thenReturn(ReplicationInProgress());
        },
        build: () => AccountsBloc(EntitiesLoadSuccess(testAccounts)),
        verify: (_) {
          verifyNever(() => replicationBloc.add(const RplStarted()));
        },
      );

      blocTest<AccountsBloc, EntitiesState<AccountEntity>>(
        'does not dispatch RplStarted when ReplicationSuspended',
        setUp: () {
          when(() => replicationBloc.state)
              .thenReturn(const ReplicationSuspended('Access issue'));
        },
        build: () => AccountsBloc(EntitiesLoadSuccess(testAccounts)),
        verify: (_) {
          verifyNever(() => replicationBloc.add(const RplStarted()));
        },
      );

      blocTest<AccountsBloc, EntitiesState<AccountEntity>>(
        'does not dispatch RplStarted on EntitiesLoaded when ReplicationSuspended',
        setUp: () {
          when(() => authBloc.state).thenReturn(
            const AccessRemote(accessToken: 'token', refreshToken: 'refresh'),
          );
          when(() => replicationBloc.state)
              .thenReturn(const ReplicationSuspended('Access issue'));
          // Mock repository to return test accounts
          final mockRepo =
              I<EntitiesRepository<AccountEntity>>() as MockAccountsRepository;
          when(() => mockRepo.readList()).thenAnswer((_) async => testAccounts);
        },
        build: () => AccountsBloc(const InitialEntitiesState()),
        act: (bloc) => bloc.add(const EntitiesLoaded<AccountEntity>()),
        expect: () => [
          isA<InitialEntitiesState<AccountEntity>>(),
          isA<EntitiesLoadInProgress<AccountEntity>>(),
          isA<EntitiesLoadSuccess<AccountEntity>>(),
        ],
        verify: (_) {
          verifyNever(() => replicationBloc.add(const RplStarted()));
        },
      );
    });
  });
}
