import 'package:app_core/app_core.dart';
import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/text_to_speech/tts_handler.dart';
import 'package:remem_me/dialogs/dialogs.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/screens/home_screen.dart';
import 'package:remem_me/services/playback_service.dart';
import 'package:remem_me/services/score_service.dart';
import 'package:remem_me/services/tts_service.dart';
import 'package:remem_me/widgets/widgets.dart';
import 'package:remem_me/widgets/zoom/zoom_cubit.dart';
import 'package:repository/repository.dart';
import 'package:rxdart/rxdart.dart';


// MARK: - Mock Classes
class MockL10n extends Mock implements L10n {}
class MockSettings extends Mock implements Settings {}
class MockBox extends Mock implements Box<String> {}
class MockAuthBloc extends Mock implements AuthBloc {}
class MockCurrentAccount extends Mock implements CurrentAccount {}
class MockNavigationCubit extends Mock implements NavigationCubit {}
class MockTranscriptionCubit extends Mock implements TranscriptionCubit {}
class MockTabBloc extends Mock implements TabBloc {}
class MockSelectionBloc extends Mock implements SelectionBloc {}
class MockAccountsBloc extends Mock implements AccountsBloc {}
class MockUndoBloc extends Mock implements UndoBloc {}
class MockVersesBloc extends Mock implements VersesBloc {}
class MockFilteredVersesBloc extends Mock implements FilteredVersesBloc {}
class MockTaggedVersesBloc extends Mock implements TaggedVersesBloc {}
class MockOrderedVersesNewBloc extends Mock implements OrderedVersesNewBloc {}
class MockOrderedVersesDueBloc extends Mock implements OrderedVersesDueBloc {}
class MockOrderedVersesKnownBloc extends Mock implements OrderedVersesKnownBloc {}
class MockOrderedVersesAllBloc extends Mock implements OrderedVersesAllBloc {}
class MockScoresBloc extends Mock implements ScoresBloc {}
class MockTtsService extends Mock implements TtsService {}
class MockTtsHandler extends Mock implements TtsHandler {}
class MockAccountsRepository extends Mock implements AccountsRepository {}
class MockReplicationBloc extends Mock implements ReplicationBloc {}
class MockConnectivityCubit extends Mock implements ConnectivityCubit {}
class MockPlaybackService extends Mock implements PlaybackService {}
class MockSubscriptionUpdatesBloc extends Mock implements SubscriptionUpdatesBloc {}

// MARK: - Fakes for fallback values
class LocaleFake extends Fake implements Locale {}
class PlaybackStateFake extends Fake implements PlaybackState {}

// MARK: - Test Data
List<Verse> _getTestVerses() => [
      Verse(
        'ref3',
        'pas3',
        id: 3,
        modified: 0,
        accountId: 1,
      ),
      Verse(
        'ref1',
        'pas1',
        id: 1,
        modified: 0,
        accountId: 1,
        tags: const {1: 'tag1'},
      ),
      Verse(
        'ref2',
        'pas2',
        id: 2,
        modified: 0,
        accountId: 1,
        tags: const {2: 'tag2'},
      ),
    ];

// MARK: - Test Helper Class
class HomeScreenTestHelper {
  // Service instances - fresh for each test
  late MockL10n l10n;
  late MockSettings settings;
  late MockBox box;
  late MockAuthBloc authBloc;
  late MockCurrentAccount currentAccount;
  late MockNavigationCubit nav;
  late MockTranscriptionCubit transcriptionCubit;
  late MockAccountsBloc accountsBloc;
  late MockUndoBloc undoBloc;
  late MockVersesBloc versesBloc;
  late MockTabBloc tabBloc;
  late MockSelectionBloc selectionBloc;
  late MockFilteredVersesBloc filteredVersesBloc;
  late MockTaggedVersesBloc taggedVersesBloc;
  late MockOrderedVersesNewBloc versesNewBloc;
  late MockOrderedVersesDueBloc versesDueBloc;
  late MockOrderedVersesKnownBloc versesKnownBloc;
  late MockOrderedVersesAllBloc versesAllBloc;
  late MockScoresBloc scoresBloc;
  late MockTtsService ttsService;
  late MockTtsHandler ttsHandler;
  late MockSubscriptionUpdatesBloc subscriptionUpdatesBloc;
  late BehaviorSubject<PlaybackState> playback;

  void createFreshInstances() {
    l10n = MockL10n();
    settings = MockSettings();
    box = MockBox();
    authBloc = MockAuthBloc();
    currentAccount = MockCurrentAccount();
    nav = MockNavigationCubit();
    transcriptionCubit = MockTranscriptionCubit();
    accountsBloc = MockAccountsBloc();
    undoBloc = MockUndoBloc();
    versesBloc = MockVersesBloc();
    tabBloc = MockTabBloc();
    selectionBloc = MockSelectionBloc();
    filteredVersesBloc = MockFilteredVersesBloc();
    taggedVersesBloc = MockTaggedVersesBloc();
    versesNewBloc = MockOrderedVersesNewBloc();
    versesDueBloc = MockOrderedVersesDueBloc();
    versesKnownBloc = MockOrderedVersesKnownBloc();
    versesAllBloc = MockOrderedVersesAllBloc();
    scoresBloc = MockScoresBloc();
    ttsService = MockTtsService();
    ttsHandler = MockTtsHandler();
    subscriptionUpdatesBloc = MockSubscriptionUpdatesBloc();
    playback = BehaviorSubject<PlaybackState>();
  }

  void setupDefaultMockBehaviors() {
    // AuthBloc
    when(() => authBloc.stream).thenAnswer((_) => NeverStream());
    when(() => authBloc.state).thenReturn(const NoAuth());
    
    // L10n
    when(() => l10n.t8(any())).thenReturn('mocked translation');
    when(() => l10n.t8(any(), any())).thenReturn('mocked translation');
    
    // Settings - MUST be registered first before creating AccountEntity
    when(() => settings.deviceId).thenReturn(0);
    when(() => settings.listenable(keys: any(named: 'keys')))
        .thenReturn(ValueNotifier(box));
    
    // CurrentAccount - create AccountEntity after Settings is registered
    when(() => currentAccount.state).thenReturn(null);
    when(() => currentAccount.stream).thenAnswer((_) => Stream.value(null));
    when(() => currentAccount.selected()).thenAnswer((_) => NeverStream());
    when(() => currentAccount.dailyGoal).thenReturn(0);
    when(() => currentAccount.id).thenReturn(1);
    when(() => currentAccount.langRef).thenReturn(const Locale('en'));
    when(() => currentAccount.language).thenReturn(const Locale('en'));
    when(() => currentAccount.topicPreferred).thenReturn(false);
    when(() => currentAccount.font).thenReturn('serif');
    when(() => currentAccount.languageDirection).thenReturn(TextDirection.ltr);
    when(() => currentAccount.langRefDirection).thenReturn(TextDirection.ltr);

    // Navigation
    when(() => nav.stream).thenAnswer((_) => NeverStream());
    when(() => nav.propagateStream).thenAnswer((_) => NeverStream());

    // TranscriptionCubit
    when(() => transcriptionCubit.stream).thenAnswer((_) =>
        Stream.fromIterable([
          const Transcription('transcription', mode: TranscriptionMode.script)
        ]));

    // AccountsBloc
    when(() => accountsBloc.stream).thenAnswer((_) => Stream.fromIterable([
          const EntitiesLoadSuccess<AccountEntity>([]),
        ]));
    when(() => accountsBloc.state).thenReturn(
        const EntitiesLoadSuccess<AccountEntity>([]));

    // UndoBloc
    when(() => undoBloc.stream).thenAnswer((_) => NeverStream());

    // TabBloc
    when(() => tabBloc.state).thenReturn(const TabState(true, VerseBox.NEW));
    when(() => tabBloc.stream).thenAnswer((_) => NeverStream());
    when(() => tabBloc.propagateStream).thenAnswer((_) => NeverStream());

    // SelectionBloc
    when(() => selectionBloc.state).thenReturn(const SelectionState({}));
    when(() => selectionBloc.stream).thenAnswer((_) => NeverStream());

    // FilteredVersesBloc
    when(() => filteredVersesBloc.state).thenReturn(FilterInProgress());
    when(() => filteredVersesBloc.stream)
        .thenAnswer((_) => Stream.fromIterable([
              FilteredVersesSuccess(
                _getTestVerses(),
                reviewedTodayFilter: ReviewedTodayFilter(DateService().today),
                queryFilter: const QueryFilter(),
              ),
            ]));

    // TaggedVersesBloc
    when(() => taggedVersesBloc.state).thenReturn(TaggedVersesInProgress());
    when(() => taggedVersesBloc.stream)
        .thenAnswer((_) => Stream.fromIterable([
              TaggedVersesSuccess(
                verses: _getTestVerses(),
                tags: const [],
              ),
            ]));

    // Ordered Verses Blocs - will be set up after service registration

    // ScoresBloc
    when(() => scoresBloc.goalReachedStream)
        .thenAnswer((_) => Stream.fromIterable([DateService().today]));
    when(() => scoresBloc.stream).thenAnswer((_) => NeverStream());
    when(() => scoresBloc.state)
        .thenReturn(const EntitiesLoadSuccess<ScoreEntity>([]));

    // TTS Services
    when(() => ttsService.speakText(any(), any(), any()))
        .thenAnswer((_) async {});
    when(() => ttsService.stop()).thenAnswer((_) async {});
    when(() => ttsHandler.playbackState).thenAnswer((_) => playback);
    when(() => ttsHandler.mediaProcessing).thenAnswer((_) => NeverStream());

    // SubscriptionUpdatesBloc
    when(() => subscriptionUpdatesBloc.stream).thenAnswer((_) => NeverStream());
    when(() => subscriptionUpdatesBloc.state).thenReturn(const SubscriptionUpdatesInitial());
  }

  void _setupOrderedVersesBlocs() {
    final testVerses = _getTestVerses();
    
    // NEW
    when(() => versesNewBloc.state)
        .thenReturn(const OrderSuccess(VerseOrder.CANON_ASC, []));
    when(() => versesNewBloc.box).thenReturn(VerseBox.NEW);
    when(() => versesNewBloc.stream).thenAnswer((_) => Stream.fromIterable([
          const OrderSuccess(VerseOrder.ALPHABET_ASC, []),
        ]));

    // DUE
    when(() => versesDueBloc.state).thenReturn(
        OrderSuccess(VerseOrder.DATE_ASC, testVerses.sublist(0, 1)));
    when(() => versesDueBloc.box).thenReturn(VerseBox.DUE);
    when(() => versesDueBloc.stream).thenAnswer((_) => Stream.fromIterable([
          OrderSuccess(VerseOrder.ALPHABET_ASC, testVerses.sublist(0, 1)),
        ]));

    // KNOWN
    when(() => versesKnownBloc.state).thenReturn(
        OrderSuccess(VerseOrder.LEVEL_ASC, testVerses.sublist(1, 3)));
    when(() => versesKnownBloc.box).thenReturn(VerseBox.KNOWN);
    when(() => versesKnownBloc.stream).thenAnswer((_) => Stream.fromIterable([
          OrderSuccess(VerseOrder.ALPHABET_ASC, testVerses.sublist(1, 3)),
        ]));

    // ALL
    when(() => versesAllBloc.state)
        .thenReturn(OrderSuccess(VerseOrder.RANDOM, testVerses));
    when(() => versesAllBloc.box).thenReturn(VerseBox.ALL);
    when(() => versesAllBloc.stream).thenAnswer((_) => Stream.fromIterable([
          OrderSuccess(VerseOrder.ALPHABET_ASC, testVerses),
        ]));
  }

  void registerAllServices() {
    I.registerSingleton<L10n>(l10n);
    I.registerSingleton<Settings>(settings);
    I.registerSingleton<CurrentAccount>(currentAccount);
    I.registerSingleton<NavigationCubit>(nav);
    I.registerSingleton<TranscriptionCubit>(transcriptionCubit);
    I.registerSingleton<AccountsBloc>(accountsBloc);
    I.registerSingleton<TabBloc>(tabBloc);
    I.registerSingleton<SelectionBloc>(selectionBloc);
    I.registerSingleton<FilteredVersesBloc>(filteredVersesBloc);
    I.registerSingleton<TaggedVersesBloc>(taggedVersesBloc);
    I.registerSingleton<OrderedVersesNewBloc>(versesNewBloc);
    I.registerSingleton<OrderedVersesDueBloc>(versesDueBloc);
    I.registerSingleton<OrderedVersesKnownBloc>(versesKnownBloc);
    I.registerSingleton<OrderedVersesAllBloc>(versesAllBloc);
    I.registerSingleton<UndoBloc>(undoBloc);
    I.registerSingleton<VersesBloc>(versesBloc);
    I.registerSingleton<ScoresBloc>(scoresBloc);
    I.registerSingleton<AuthBloc>(authBloc);
    I.registerSingleton<TtsService>(ttsService);
    I.registerSingleton<TtsHandler>(ttsHandler);
    I.registerSingleton<SubscriptionUpdatesBloc>(subscriptionUpdatesBloc);
    I.registerSingleton<ScoreService>(ScoreService());
    I.registerSingleton<ZoomCubit>(ZoomCubit());
    I.registerSingleton<DateService>(DateService());
    
    // Setup account state and ordered verses after Settings is registered
    setupAccountStateWithAccount();
    _setupOrderedVersesBlocs();
  }
  
  void setupAccountStateWithAccount() {
    // Now that Settings is registered, we can create AccountEntity safely
    when(() => currentAccount.state)
        .thenReturn(Account.fromEntity(AccountEntity('test', id: 1)));
    when(() => currentAccount.stream).thenAnswer((_) => Stream.fromIterable([
          Account.fromEntity(AccountEntity('test', id: 1)),
        ]));
  }

  Widget createHomeScreen({bool isBoxed = true}) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AccountsBloc>.value(value: I<AccountsBloc>()),
        BlocProvider<UndoBloc>.value(value: I<UndoBloc>()),
        BlocProvider<FilteredVersesBloc>.value(value: I<FilteredVersesBloc>()),
        BlocProvider<TaggedVersesBloc>.value(value: I<TaggedVersesBloc>()),
        BlocProvider<TabBloc>.value(value: I<TabBloc>()),
        BlocProvider<SelectionBloc>.value(value: I<SelectionBloc>()),
        BlocProvider<TranscriptionCubit>.value(value: I<TranscriptionCubit>()),
        BlocProvider<ScoresBloc>.value(value: I<ScoresBloc>()),
        BlocProvider<SubscriptionUpdatesBloc>.value(value: I<SubscriptionUpdatesBloc>()),
      ],
      child: MediaQuery(
        data: const MediaQueryData(),
        child: Localizations(
          locale: const Locale('en', 'gb'),
          delegates: const <LocalizationsDelegate<dynamic>>[
            DefaultWidgetsLocalizations.delegate,
            DefaultMaterialLocalizations.delegate,
          ],
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Overlay(
              initialEntries: [
                OverlayEntry(builder: (context) {
                  return HomeScreen(isBoxed);
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void cleanup() {
    I.reset();
    playback.close();
  }

  // MARK: - Specialized Test Setup Methods
  
  void setupUninitializedTabBloc() {
    when(() => tabBloc.state)
        .thenReturn(const TabState(false, VerseBox.NEW, 0, false));
  }

  void setupSearchActiveState({bool withSelection = false}) {
    final testVerses = _getTestVerses();
    
    when(() => filteredVersesBloc.state).thenReturn(
      FilteredVersesSuccess(
        testVerses,
        reviewedTodayFilter: ReviewedTodayFilter(DateService().today),
        queryFilter: const QueryFilter(),
      ),
    );
    
    if (withSelection) {
      when(() => selectionBloc.state).thenReturn(
        SelectionState({1: testVerses[0]}, isSearchActive: true),
      );
    } else {
      when(() => selectionBloc.state).thenReturn(
        const SelectionState({}, isSearchActive: true),
      );
    }
  }

  void setupTabStateChange(VerseBox box, {bool isBoxed = true}) {
    when(() => tabBloc.propagateStream)
        .thenAnswer((_) => Stream.fromIterable([
              TabState(isBoxed, box),
            ]));
  }

  Future<MockTabBloc> setupNoAccountScenario() async {
    // Create specialized TabBloc for no-account test
    final testTabBloc = MockTabBloc();
    when(() => testTabBloc.state)
        .thenReturn(const TabState(false, VerseBox.NEW, 0, false));
    when(() => testTabBloc.stream).thenAnswer((_) => NeverStream());
    when(() => testTabBloc.propagateStream).thenAnswer((_) => NeverStream());

    // Setup no account CurrentAccount
    final testCurrentAccount = MockCurrentAccount();
    when(() => testCurrentAccount.state).thenReturn(null);
    when(() => testCurrentAccount.selected()).thenAnswer((_) => Stream.value(null));
    when(() => testCurrentAccount.stream).thenAnswer((_) => Stream.value(null));
    when(() => testCurrentAccount.dailyGoal).thenReturn(0);
    when(() => testCurrentAccount.id).thenReturn(-1);
    when(() => testCurrentAccount.langRef).thenReturn(const Locale('en'));
    when(() => testCurrentAccount.language).thenReturn(const Locale('en'));
    when(() => testCurrentAccount.topicPreferred).thenReturn(false);
    when(() => testCurrentAccount.font).thenReturn('serif');
    when(() => testCurrentAccount.languageDirection).thenReturn(TextDirection.ltr);
    when(() => testCurrentAccount.langRefDirection).thenReturn(TextDirection.ltr);

    // Setup additional services needed for AccountsBloc
    final services = _createAccountsBlocDependencies();
    
    // Override services in GetIt
    _overrideServicesForNoAccountTest(testTabBloc, testCurrentAccount, services);

    // Create real AccountsBloc to trigger the listener
    final realAccountsBloc = AccountsBloc();
    I.unregister<AccountsBloc>();
    I.registerSingleton<AccountsBloc>(realAccountsBloc);

    return testTabBloc;
  }

  Map<String, dynamic> _createAccountsBlocDependencies() {
    final testAuthBloc = MockAuthBloc();
    when(() => testAuthBloc.stream).thenAnswer((_) => NeverStream());
    when(() => testAuthBloc.state).thenReturn(const NoAuth());

    final testRepo = MockAccountsRepository();
    when(() => testRepo.readList()).thenAnswer((_) async => []);

    final testReplicationBloc = MockReplicationBloc();
    when(() => testReplicationBloc.stream).thenAnswer((_) => NeverStream());
    when(() => testReplicationBloc.state).thenReturn(ReplicationInitial());

    final testConnectivityCubit = MockConnectivityCubit();
    when(() => testConnectivityCubit.stream).thenAnswer((_) => NeverStream());

    final testUndoBloc = MockUndoBloc();
    when(() => testUndoBloc.stream).thenAnswer((_) => NeverStream());

    final testTtsHandler = MockTtsHandler();
    when(() => testTtsHandler.stop()).thenAnswer((_) async {});
    when(() => testTtsHandler.playbackState).thenAnswer((_) => playback);

    final testPlaybackService = MockPlaybackService();
    when(() => testPlaybackService.init).thenAnswer((_) async {});
    when(() => testPlaybackService.createMediaItems(any())).thenReturn([]);
    when(() => testPlaybackService.activateSession()).thenAnswer((_) async => true);
    when(() => testPlaybackService.played(any(), any(), any(), any())).thenReturn(
        PlaybackState(processingState: AudioProcessingState.ready));
    when(() => testPlaybackService.stopped(any())).thenReturn(
        PlaybackState(processingState: AudioProcessingState.ready));
    when(() => testPlaybackService.paused(any())).thenReturn(
        PlaybackState(processingState: AudioProcessingState.ready));

    return {
      'authBloc': testAuthBloc,
      'repo': testRepo,
      'replicationBloc': testReplicationBloc,
      'connectivityCubit': testConnectivityCubit,
      'undoBloc': testUndoBloc,
      'ttsHandler': testTtsHandler,
      'playbackService': testPlaybackService,
    };
  }

  void _overrideServicesForNoAccountTest(
    MockTabBloc testTabBloc,
    MockCurrentAccount testCurrentAccount,
    Map<String, dynamic> services,
  ) {
    // Unregister existing services safely
    if (I.isRegistered<TabBloc>()) I.unregister<TabBloc>();
    if (I.isRegistered<CurrentAccount>()) I.unregister<CurrentAccount>();
    if (I.isRegistered<AuthBloc>()) I.unregister<AuthBloc>();
    if (I.isRegistered<EntitiesRepository<AccountEntity>>()) {
      I.unregister<EntitiesRepository<AccountEntity>>();
    }
    if (I.isRegistered<TtsHandler>()) I.unregister<TtsHandler>();

    // Register test services
    I.registerSingleton<TabBloc>(testTabBloc);
    I.registerSingleton<CurrentAccount>(testCurrentAccount);
    I.registerSingleton<AuthBloc>(services['authBloc']);
    I.registerSingleton<EntitiesRepository<AccountEntity>>(services['repo']);
    I.registerSingleton<TtsHandler>(services['ttsHandler']);

    // Register optional services if not already present
    if (!I.isRegistered<ReplicationBloc>()) {
      I.registerSingleton<ReplicationBloc>(services['replicationBloc']);
    }
    if (!I.isRegistered<ConnectivityCubit>()) {
      I.registerSingleton<ConnectivityCubit>(services['connectivityCubit']);
    }
    if (!I.isRegistered<PlaybackService>()) {
      I.registerSingleton<PlaybackService>(services['playbackService']);
    }
  }
}

// MARK: - Main Test Suite
void main() {
  group('HomeScreen', () {
    late HomeScreenTestHelper helper;

    setUpAll(() {
      // Only register fallback values once
      registerFallbackValue(LocaleFake());
      registerFallbackValue(PlaybackStateFake());
    });

    setUp(() {
      helper = HomeScreenTestHelper();
      helper.createFreshInstances();
      helper.setupDefaultMockBehaviors();
      helper.registerAllServices();
    });

    tearDown(() {
      helper.cleanup();
    });

    group('Basic UI Tests', () {
      testWidgets('TabBarView should be initiated', (tester) async {
        await tester.pumpWidget(helper.createHomeScreen());
        
        final titleFinder = find.text('test');
        expect(titleFinder, findsOneWidget);
        
        final tabBarView = tester.widget(find.byKey(const ValueKey('tabBarView')));
        expect((tabBarView as TabBarView).controller?.index, 0);
      });

      testWidgets('Shows loading indicator when tab not initialized', (tester) async {
        helper.setupUninitializedTabBloc();
        
        await tester.pumpWidget(helper.createHomeScreen());
        
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
      });
    });

    group('Tab Navigation Tests', () {
      testWidgets('Tab controller should be updated on TabEvent', (tester) async {
        helper.setupTabStateChange(VerseBox.KNOWN);
        
        await tester.pumpWidget(helper.createHomeScreen());
        
        final tabBarView = tester.widget(find.byKey(const ValueKey('tabBarView')));
        expect((tabBarView as TabBarView).controller?.index, 2);
      });

      testWidgets('Tab view should be updated on TabEvent', (tester) async {
        helper.setupTabStateChange(VerseBox.KNOWN);
        
        await tester.pumpWidget(helper.createHomeScreen());
        expect(find.byType(OrderedVerses), findsNWidgets(1));
        await tester.pumpAndSettle();
        expect(find.byType(SelectableVerseTile), findsNWidgets(2));
      });

      testWidgets('Tabs should not be visible when not boxed', (tester) async {
        helper.setupTabStateChange(VerseBox.KNOWN, isBoxed: false);
        
        await tester.pumpWidget(helper.createHomeScreen(isBoxed: false));
        expect(find.byType(OrderedVerses), findsNWidgets(1));
        expect(find.byType(BoxAllBar), findsNWidgets(1));
        await tester.pumpAndSettle();
        expect(find.byType(SelectableVerseTile), findsNWidgets(3));
      });
    });

    group('Search Bar Tests', () {
      testWidgets('SearchVersesBar is visible', (tester) async {
        helper.setupSearchActiveState();
        
        await tester.pumpWidget(helper.createHomeScreen());
        await tester.pumpAndSettle();

        final searchBarFinder = find.byType(SearchVersesBar);
        final selectionBarFinder = find.byType(SelectionBar);

        expect(searchBarFinder, findsOneWidget);
        expect(selectionBarFinder, findsNothing);
      });

      testWidgets('SearchVersesBar does not cover SelectionBar', (tester) async {
        helper.setupSearchActiveState(withSelection: true);
        
        await tester.pumpWidget(helper.createHomeScreen());
        await tester.pumpAndSettle();

        final searchBarFinder = find.byType(SearchVersesBar);
        final selectionBarFinder = find.byType(SelectionBar);

        expect(searchBarFinder, findsNothing);
        expect(selectionBarFinder, findsOneWidget);
      });
    });

    group('TTS and Transcription Tests', () {
      testWidgets('Transcription is displayed', (tester) async {
        await tester.pumpWidget(helper.createHomeScreen());
        await tester.pumpAndSettle();

        helper.playback.add(
          PlaybackState(processingState: AudioProcessingState.ready),
        );
        await tester.pumpAndSettle();

        final fabFinder = find.byType(TtsFabRow);
        final transcriptionDialogFinder = find.byType(TranscriptionDialog);
        final transcriptionFinder = find.text('transcription');
        expect(fabFinder, findsOneWidget);
        expect(transcriptionDialogFinder, findsOneWidget);
        expect(transcriptionFinder, findsOneWidget);
      });
    });

    group('Account Management Tests', () {
      testWidgets('Tab initialization when no account exists', (tester) async {
        final testTabBloc = await helper.setupNoAccountScenario();
        
        await tester.pumpWidget(helper.createHomeScreen());

        // Should show loading indicator when tab not initialized
        expect(find.byType(CircularProgressIndicator), findsOneWidget);

        // Verify TabInitialized event was called with NEW box for no account
        verify(() => testTabBloc.add(
            const TabInitialized(VerseBox.NEW, isBoxed: true)
        )).called(1);
      });
    });
  });
}