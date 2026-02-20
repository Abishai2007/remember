import 'dart:async';
import 'dart:convert';

import 'package:app_core/app_core.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/collections/collections.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/paths/paths.dart';
import 'package:repository/repository.dart';
import 'package:rxdart/rxdart.dart';

class MockNavigationCubit extends Mock implements NavigationCubit {}

class MockCurrentAccount extends Mock implements CurrentAccount {}

class MockHttpClient extends Mock implements http.Client {}

class MockSettings extends Mock implements Settings {}

class MockVersesBloc extends Mock implements VersesBloc {}

class MockUndoBloc extends Mock implements UndoBloc {}

class MockVersesRepository extends Mock
    implements EntitiesRepositoryHttp<VerseEntity> {}

class AppRoutePathFake extends Fake implements AppRoutePath {}

class EntitiesEventFake extends Fake implements EntitiesEvent<VerseEntity> {}

class UndoEventFake extends Fake implements UndoEvent {}

const _shareVerseJson = {
  'id': 42,
  'reference': 'John 3:16',
  'passage': 'For God so loved the world',
  'source': null,
  'topic': null,
  'image': null,
  'publisher': {
    'id': 1,
    'name': 'Test Publisher',
    'language': 'en',
    'lang_ref': 'en',
    'reference_included': true,
    'topic_preferred': false,
    'canon': 'protestant',
    'font_type': 'Sans',
  },
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockNavigationCubit nav;
  late MockCurrentAccount currentAccount;
  late MockHttpClient httpClient;
  late MockSettings settings;
  late MockVersesBloc versesBloc;
  late MockUndoBloc undoBloc;

  setUpAll(() {
    registerFallbackValue(AppRoutePathFake());
    registerFallbackValue(Uri.parse('https://example.com'));
    registerFallbackValue(EntitiesEventFake());
    registerFallbackValue(UndoEventFake());
  });

  setUp(() {
    // Reset GetIt
    if (I.isRegistered<NavigationCubit>()) I.unregister<NavigationCubit>();
    if (I.isRegistered<CurrentAccount>()) I.unregister<CurrentAccount>();
    if (I.isRegistered<http.Client>()) I.unregister<http.Client>();
    if (I.isRegistered<Settings>()) I.unregister<Settings>();
    if (I.isRegistered<VersesBloc>()) I.unregister<VersesBloc>();
    if (I.isRegistered<UndoBloc>()) I.unregister<UndoBloc>();
    if (I.isRegistered<EntitiesRepositoryHttp<VerseEntity>>()) {
      I.unregister<EntitiesRepositoryHttp<VerseEntity>>();
    }

    nav = MockNavigationCubit();
    currentAccount = MockCurrentAccount();
    httpClient = MockHttpClient();
    settings = MockSettings();
    versesBloc = MockVersesBloc();
    undoBloc = MockUndoBloc();

    // Default nav stubs
    when(() => nav.stream).thenAnswer((_) => NeverStream());
    when(() => nav.propagateStream).thenAnswer((_) => NeverStream());
    when(() => nav.state).thenReturn(const SharePath(verseId: 42));
    when(() => nav.go(any())).thenReturn(null);
    when(() => nav.goHome()).thenReturn(null);

    // Settings stub for replicationUri
    when(() => settings.get(Settings.RPL_SERVER))
        .thenReturn('https://rpl.remem.me');
    when(() => settings.deviceId).thenReturn(0);

    // CurrentAccount stubs
    when(() => currentAccount.setPublisher(any()))
        .thenAnswer((_) async {});

    // HTTP client stub returning valid share verse JSON
    when(() => httpClient.get(any(), headers: any(named: 'headers')))
        .thenAnswer((_) async => http.Response(
              json.encode(_shareVerseJson),
              200,
            ));

    I.registerSingleton<NavigationCubit>(nav);
    I.registerSingleton<CurrentAccount>(currentAccount);
    I.registerSingleton<http.Client>(httpClient);
    I.registerSingleton<Settings>(settings);
    I.registerSingleton<VersesBloc>(versesBloc);
    I.registerSingleton<UndoBloc>(undoBloc);
    I.registerSingleton<EntitiesRepositoryHttp<VerseEntity>>(
        MockVersesRepository());
  });

  tearDown(() async {
    if (I.isRegistered<NavigationCubit>()) I.unregister<NavigationCubit>();
    if (I.isRegistered<CurrentAccount>()) I.unregister<CurrentAccount>();
    if (I.isRegistered<http.Client>()) I.unregister<http.Client>();
    if (I.isRegistered<Settings>()) I.unregister<Settings>();
    if (I.isRegistered<VersesBloc>()) I.unregister<VersesBloc>();
    if (I.isRegistered<UndoBloc>()) I.unregister<UndoBloc>();
    if (I.isRegistered<EntitiesRepositoryHttp<VerseEntity>>()) {
      I.unregister<EntitiesRepositoryHttp<VerseEntity>>();
    }
  });

  group('Navigation & Publisher lifecycle', () {
    blocTest<ShareFlashcardBloc, FlashcardState>(
      'fetches verse, sets publisher, and emits FlashcardRun on SharePath',
      setUp: () {
        when(() => nav.stream).thenAnswer(
          (_) => Stream.value(const SharePath(verseId: 42)),
        );
      },
      build: () => ShareFlashcardBloc(repository: I()),
      wait: const Duration(milliseconds: 100),
      expect: () => [
        isA<FlashcardLoadInProgress>(),
        isA<FlashcardRun>()
            .having((r) => r.box, 'box', VerseBox.ALL)
            .having((r) => r.inverse, 'inverse', false)
            .having((r) => r.discrete, 'discrete', true)
            .having((r) => r.verses, 'verses', hasLength(1))
            .having(
                (r) => r.verse.reference, 'reference', 'John 3:16'),
      ],
      verify: (_) {
        verify(() => currentAccount.setPublisher(any(
          that: isA<Publisher>().having((p) => p.name, 'name', 'Test Publisher'),
        ))).called(1);
        verify(() => httpClient.get(
          any(that: predicate<Uri>((uri) => uri.path.contains('/v1/share/42/'))),
          headers: any(named: 'headers'),
        )).called(1);
      },
    );

    blocTest<ShareFlashcardBloc, FlashcardState>(
      'clears publisher and emits FlashcardLoadInProgress when nav leaves SharePath',
      setUp: () {
        when(() => nav.stream).thenAnswer(
          (_) => Stream.fromIterable([
            const SharePath(verseId: 42),
            HomePath(),
          ]),
        );
      },
      build: () => ShareFlashcardBloc(repository: I()),
      wait: const Duration(milliseconds: 200),
      expect: () => [
        isA<FlashcardLoadInProgress>(),
        isA<FlashcardRun>(),
        isA<FlashcardLoadInProgress>(),
      ],
      verify: (_) {
        // setPublisher(null) called once from mapCancelledToState + once from close()
        verify(() => currentAccount.setPublisher(null)).called(2);
      },
    );

    blocTest<ShareFlashcardBloc, FlashcardState>(
      'navigates to CollectionsPath on FetchException (non-200 response)',
      setUp: () {
        when(() => httpClient.get(any(), headers: any(named: 'headers')))
            .thenAnswer((_) async => http.Response('Not Found', 404));
        when(() => nav.state).thenReturn(const SharePath(verseId: 99));
        when(() => nav.stream).thenAnswer(
          (_) => Stream.value(const SharePath(verseId: 99)),
        );
      },
      build: () => ShareFlashcardBloc(repository: I()),
      wait: const Duration(milliseconds: 100),
      expect: () => [
        isA<FlashcardLoadInProgress>(),
      ],
      verify: (_) {
        verify(() => nav.go(any(that: isA<CollectionsPath>()))).called(1);
        // Publisher should NOT have been set (fetch failed before setPublisher)
        verifyNever(() => currentAccount.setPublisher(
            any(that: isA<Publisher>())));
      },
    );
  });

  group('Import & Study flows', () {
    blocTest<ShareFlashcardBloc, FlashcardState>(
      'import copies verse to VersesBloc and UndoBloc and navigates home',
      setUp: () {
        when(() => nav.stream).thenAnswer(
          (_) => Stream.value(const SharePath(verseId: 42)),
        );
        when(() => currentAccount.state)
            .thenReturn(Account('tester', id: 5, books: const {}));
      },
      build: () => ShareFlashcardBloc(repository: I()),
      act: (bloc) async {
        // Wait for FlashcardRun state from the nav subscription
        await Future.delayed(const Duration(milliseconds: 100));
        bloc.add(const FlashcardImported());
      },
      wait: const Duration(milliseconds: 200),
      expect: () => [
        isA<FlashcardLoadInProgress>(),
        isA<FlashcardRun>(),
      ],
      verify: (_) {
        final versesCapture = verify(
          () => versesBloc.add(captureAny()),
        ).captured;
        expect(versesCapture, hasLength(1));
        final addedEvent = versesCapture.first as EntitiesAdded<VerseEntity>;
        expect(addedEvent.entities, hasLength(1));
        expect(addedEvent.entities.first.accountId, 5);
        // ID should be different from original (generated by IdGenerator)
        expect(addedEvent.entities.first.id, isNot(42));

        verify(() => undoBloc.add(any(that: isA<UndoAdded>()))).called(1);
        verify(() => nav.goHome()).called(1);
      },
    );

    blocTest<ShareFlashcardBloc, FlashcardState>(
      'import does nothing when currentAccount has no Account',
      setUp: () {
        when(() => nav.stream).thenAnswer(
          (_) => Stream.value(const SharePath(verseId: 42)),
        );
        // currentAccount.state returns null (no logged-in account)
        when(() => currentAccount.state).thenReturn(null);
      },
      build: () => ShareFlashcardBloc(repository: I()),
      act: (bloc) async {
        await Future.delayed(const Duration(milliseconds: 100));
        bloc.add(const FlashcardImported());
      },
      wait: const Duration(milliseconds: 200),
      expect: () => [
        isA<FlashcardLoadInProgress>(),
        isA<FlashcardRun>(),
      ],
      verify: (_) {
        verifyNever(() => versesBloc.add(any()));
        verifyNever(() => undoBloc.add(any()));
        verifyNever(() => nav.goHome());
      },
    );

    blocTest<ShareFlashcardBloc, FlashcardState>(
      'FlashcardStudied navigates to ShareStudyPath',
      setUp: () {
        when(() => nav.stream).thenAnswer(
          (_) => Stream.value(const SharePath(verseId: 42)),
        );
      },
      build: () => ShareFlashcardBloc(repository: I()),
      act: (bloc) async {
        await Future.delayed(const Duration(milliseconds: 100));
        bloc.add(FlashcardStudied());
      },
      wait: const Duration(milliseconds: 200),
      expect: () => [
        isA<FlashcardLoadInProgress>(),
        isA<FlashcardRun>(),
      ],
      verify: (_) {
        verify(() => nav.go(any(that: isA<ShareStudyPath>()))).called(1);
      },
    );
  });
}
