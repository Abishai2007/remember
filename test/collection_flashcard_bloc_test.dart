import 'package:app_core/app_core.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/collections/collections.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/paths/paths.dart';
import 'package:repository/repository.dart';

// Mock dependencies
class MockCollectionDetailBloc extends Mock implements CollectionDetailBloc {}
class MockNavigationCubit extends Mock implements NavigationCubit {}
class MockSettings extends Mock implements Settings {}

void main() {
  late MockCollectionDetailBloc mockCollectionBloc;
  late MockNavigationCubit mockNav;
  late CollectionFlashcardBloc bloc;
  late List<Verse> testVerses;
  late Collection testCollection;

  setUpAll(() {
    registerFallbackValue(const FlashcardInitiated(0));
    registerFallbackValue(CollectionsPath());
    
    // Setup Settings mock for Entity constructors
    final settings = MockSettings();
    when(() => settings.deviceId).thenReturn(1);
    I.registerSingleton<Settings>(settings);
  });

  setUp(() {
    mockCollectionBloc = MockCollectionDetailBloc();
    mockNav = MockNavigationCubit();
    
    // Setup navigation cubit
    when(() => mockNav.state).thenReturn(CollectionsPath());
    when(() => mockNav.propagateStream).thenAnswer((_) => Stream.empty());
    
    // Unregister if already registered
    if (I.isRegistered<NavigationCubit>()) {
      I.unregister<NavigationCubit>();
    }
    I.registerSingleton<NavigationCubit>(mockNav);

    // Create test data inside setUp after Settings is registered
    testVerses = [
      Verse('ref1', 'passage1', id: 1),
      Verse('ref2', 'passage2', id: 2),
    ];

    testCollection = Collection(
      1,
      'Test Collection',
      'Test Collection',
      verses: testVerses,
      description: '',
      publisher: Publisher(
        1, 'pub',
        language: Locale('en'),
        langRef: Locale('en'),
        referenceIncluded: true,
        topicPreferred: false,
        canon: Canon.protestant,
        fontType: FontType.Serif,
      ),
      created: LocalDate.today(),
      modified: 1000,
    );

    bloc = CollectionFlashcardBloc(collectionBloc: mockCollectionBloc);
  });

  tearDown(() {
    bloc.close();
    // Don't reset GetIt to keep Settings registered for next test
  });

  tearDownAll(() {
    I.reset();
  });

  group('CollectionFlashcardBloc', () {

    blocTest<CollectionFlashcardBloc, FlashcardState>(
      'emits correct FlashcardLoaded for normal mode (secondary: false)',
      setUp: () {
        when(() => mockCollectionBloc.stream).thenAnswer(
          (_) => Stream.value(CollectionDetailLoadSuccess(
            testCollection,
            loadingVerses: false,
          )),
        );
        when(() => mockCollectionBloc.state).thenReturn(
          CollectionDetailLoadSuccess(
            testCollection,
            loadingVerses: false,
          ),
        );
      },
      build: () => bloc,
      act: (bloc) => bloc.add(FlashcardInitiated(1, secondary: false)),
      expect: () => [
        isA<FlashcardRun>()
          .having((state) => state.inverse, 'inverse', false)
          .having((state) => state.quizzing, 'quizzing', true)
          .having((state) => state.discrete, 'discrete', true)
          .having((state) => state.box, 'box', null)
          .having((state) => state.verses, 'verses', testVerses)
          .having((state) => state.index, 'index', 0),
      ],
    );

    blocTest<CollectionFlashcardBloc, FlashcardState>(
      'emits correct FlashcardLoaded for secondary mode (secondary: true)',
      setUp: () {
        when(() => mockCollectionBloc.stream).thenAnswer(
          (_) => Stream.value(CollectionDetailLoadSuccess(
            testCollection,
            loadingVerses: false,
          )),
        );
        when(() => mockCollectionBloc.state).thenReturn(
          CollectionDetailLoadSuccess(
            testCollection,
            loadingVerses: false,
          ),
        );
      },
      build: () => bloc,
      act: (bloc) => bloc.add(FlashcardInitiated(1, secondary: true)),
      expect: () => [
        isA<FlashcardRun>()
          .having((state) => state.inverse, 'inverse', true)
          .having((state) => state.quizzing, 'quizzing', false)
          .having((state) => state.discrete, 'discrete', true)
          .having((state) => state.box, 'box', null)
          .having((state) => state.verses, 'verses', testVerses)
          .having((state) => state.index, 'index', 0),
      ],
    );
  });
}