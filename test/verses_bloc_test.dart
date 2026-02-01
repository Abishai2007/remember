import 'dart:ui';

import 'package:app_core/app_core.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/verses/verses_event.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/home_widget_service.dart';
import 'package:repository/repository.dart';
import 'package:rxdart/rxdart.dart';

class MockSettings extends Mock implements Settings {}

class MockHomeWidgetService extends Mock implements HomeWidgetService {}

class MockCurrentAccount extends Mock implements CurrentAccount {}

class MockVersesRepository extends Mock implements VersesRepository {}

class MockAuthBloc extends Mock implements AuthBloc {}


void main() {
  group('VersesBloc', () {
    late VersesBloc versesBloc;
    late List<Verse> testVerses;

    setUpAll(() {
      TestWidgetsFlutterBinding.ensureInitialized();
      final settings = MockSettings();
      when(() => settings.deviceId).thenReturn(0);
      I.registerSingleton<Settings>(settings);
      final authBloc = MockAuthBloc();
      when(() => authBloc.stream).thenAnswer((_) => NeverStream());
      I.registerSingleton<AuthBloc>(authBloc);
      final homeWidgetService = MockHomeWidgetService();
      when(() => homeWidgetService.update(any()))
          .thenAnswer((_) => Future.value(false));
      I.registerSingleton<HomeWidgetService>(homeWidgetService);
      I.registerSingleton<CurrentAccount>(CurrentAccount());
      final versesRepository = MockVersesRepository();
      I.registerSingleton<EntitiesRepository<VerseEntity>>(versesRepository);

      testVerses = [
        Verse(
          'ref3',
          'pas3',
          id: 3,
          modified: 0,
          accountId: 1,
          review: DateService().today,
          level: 2,
          due: DateService().today,
        ),
        Verse(
          'ref1',
          'pas1',
          id: 1,
          modified: 0,
          accountId: 1,
        ),
        Verse(
          'ref2',
          'pas2',
          id: 2,
          modified: 0,
          accountId: 1,
        ),
      ];
    });

    setUp(() {
      versesBloc = VersesBloc();
    });

    tearDown(() async {
      await versesBloc.close();
    });

    blocTest<VersesBloc, EntitiesState<VerseEntity>>(
      'emits updated [VersesLoadSuccess] when AccountModified is added',
      build: () {
        versesBloc =
            VersesBloc(initialState: EntitiesLoadSuccess<Verse>(testVerses));
        return versesBloc;
      },
      act: (bloc) => bloc.add(AccountModified()),
      expect: () => [
        EntitiesLoadSuccess<Verse>(
          testVerses,
          true,
        ),
        EntitiesLoadSuccess<Verse>(
          [
            Verse(
              'ref3',
              'pas3',
              id: 3,
              modified: 0,
              accountId: 1,
              rank: 0,
              review: DateService().today,
              level: 2,
              due: DateService().today + 2,
            ),
            Verse(
              'ref1',
              'pas1',
              id: 1,
              modified: 0,
              accountId: 1,
              rank: 0,
            ),
            Verse(
              'ref2',
              'pas2',
              id: 2,
              modified: 0,
              accountId: 1,
              rank: 0,
            ),
          ],
          false,
        ),
      ],
    );

    group('account modification subscription', () {
      late CurrentAccount currentAccount;
      late MockSettings settings;
      late MockVersesRepository versesRepository;

      Account account1({Locale langRef = const Locale('en')}) =>
          Account('test', id: 1, modified: 0, langRef: langRef, books: const {});

      Account account2({Locale langRef = const Locale('en')}) =>
          Account('test', id: 2, modified: 0, langRef: langRef, books: const {});

      setUp(() {
        currentAccount = I<CurrentAccount>();
        settings = I<Settings>() as MockSettings;
        versesRepository =
            I<EntitiesRepository<VerseEntity>>() as MockVersesRepository;
        when(() => settings.put(any(), any())).thenAnswer((_) async {});
        when(() => versesRepository.readList(accountId: any(named: 'accountId')))
            .thenAnswer((_) async => []);
      });

      /// Pumps the event loop to let bloc process async events
      /// (stream delivery, compute isolates, sequential event handling).
      Future<void> pumpEventQueue() async {
        await Future<void>.delayed(Duration.zero);
        await Future<void>.delayed(Duration.zero);
        await Future<void>.delayed(Duration.zero);
      }

      blocTest<VersesBloc, EntitiesState<VerseEntity>>(
        'langRef change on same account triggers AccountModified',
        setUp: () {
          currentAccount.setAccount(account1(langRef: const Locale('en')));
        },
        build: () => VersesBloc(
            initialState: EntitiesLoadSuccess<Verse>(testVerses)),
        act: (bloc) async {
          currentAccount.setAccount(account1(langRef: const Locale('fr')));
          await pumpEventQueue();
        },
        expect: () => [
          EntitiesLoadSuccess<Verse>(testVerses, true),
          isA<EntitiesLoadSuccess<Verse>>(),
        ],
      );

      blocTest<VersesBloc, EntitiesState<VerseEntity>>(
        'langRef change after account id change still triggers AccountModified',
        setUp: () {
          currentAccount.setAccount(account1());
          when(() => versesRepository.readList(accountId: 2))
              .thenAnswer((_) async => testVerses
                  .map((v) => VerseEntity(v.reference, v.passage,
                      id: v.id, modified: v.modified, accountId: 2))
                  .toList());
        },
        build: () => VersesBloc(
            initialState: EntitiesLoadSuccess<Verse>(testVerses)),
        act: (bloc) async {
          currentAccount.setAccount(account2(langRef: const Locale('en')));
          await pumpEventQueue();
          currentAccount.setAccount(account2(langRef: const Locale('fr')));
          await pumpEventQueue();
        },
        expect: () => [
          // Account id change triggers EntitiesLoaded → load in progress
          isA<EntitiesLoadInProgress<VerseEntity>>(),
          // Then load success from readList
          isA<EntitiesLoadSuccess<Verse>>(),
          // langRef change triggers AccountModified → isUpdating: true
          isA<EntitiesLoadSuccess<Verse>>()
              .having((s) => s.isUpdating, 'isUpdating', true),
          // Then refreshed success
          isA<EntitiesLoadSuccess<Verse>>()
              .having((s) => s.isUpdating, 'isUpdating', false),
        ],
      );

      blocTest<VersesBloc, EntitiesState<VerseEntity>>(
        'distinct gets stuck after id change suppression',
        setUp: () {
          currentAccount.setAccount(account1(langRef: const Locale('en')));
          when(() => versesRepository.readList(accountId: 2))
              .thenAnswer((_) async => testVerses
                  .map((v) => VerseEntity(v.reference, v.passage,
                      id: v.id, modified: v.modified, accountId: 2))
                  .toList());
        },
        build: () => VersesBloc(
            initialState: EntitiesLoadSuccess<Verse>(testVerses)),
        act: (bloc) async {
          // 1st emission: same-id field change. Old code: skip(1) consumes,
          // distinct remembers account1_fr. New code: pairwise detects change.
          currentAccount.setAccount(account1(langRef: const Locale('fr')));
          await pumpEventQueue();
          // 2nd emission: id change. Old code: distinct compares account1_fr
          // vs account2_en → different ids → suppressed, still remembers
          // account1_fr. New code: pairwise filters (different ids).
          currentAccount.setAccount(account2(langRef: const Locale('en')));
          await pumpEventQueue();
          // 3rd emission: same-id field change on account2. Old code: distinct
          // compares account1_fr vs account2_fr → different ids → STUCK,
          // suppressed forever. New code: pairwise sees [account2_en,
          // account2_fr] → same id, different langRef → fires.
          currentAccount.setAccount(account2(langRef: const Locale('fr')));
          await pumpEventQueue();
        },
        expect: () => [
          // langRef change on account1 → AccountModified
          isA<EntitiesLoadSuccess<Verse>>()
              .having((s) => s.isUpdating, 'isUpdating', true),
          isA<EntitiesLoadSuccess<Verse>>()
              .having((s) => s.isUpdating, 'isUpdating', false),
          // id change → EntitiesLoaded via selected()
          isA<EntitiesLoadInProgress<VerseEntity>>(),
          isA<EntitiesLoadSuccess<Verse>>(),
          // langRef change on account2 → AccountModified
          // (old distinct code: STUCK — never fires)
          isA<EntitiesLoadSuccess<Verse>>()
              .having((s) => s.isUpdating, 'isUpdating', true),
          isA<EntitiesLoadSuccess<Verse>>()
              .having((s) => s.isUpdating, 'isUpdating', false),
        ],
      );

      blocTest<VersesBloc, EntitiesState<VerseEntity>>(
        'unchanged fields do not trigger AccountModified',
        setUp: () {
          currentAccount.setAccount(account1(langRef: const Locale('en')));
        },
        build: () => VersesBloc(
            initialState: EntitiesLoadSuccess<Verse>(testVerses)),
        act: (bloc) async {
          currentAccount.setAccount(account1(langRef: const Locale('en')));
          await pumpEventQueue();
        },
        expect: () => [],
      );
    });
  });
}
