import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/screens/tags_screen.dart';
import 'package:repository/repository.dart';
import 'package:rxdart/rxdart.dart';

import '../shared_mocks.dart';

// Mock classes
class MockBox extends Mock implements Box<String> {}

class MockAuthBloc extends Mock implements AuthBloc {}

class MockTagsBloc extends Mock implements TagsBloc {}

class MockVersesBloc extends Mock implements VersesBloc {}

class MockTagsRepositoryHive extends Mock
    implements EntitiesRepositoryHive<TagEntity> {}

class MockDecksRepository extends Mock implements DecksRepository {}

class MockNavigationCubit extends Mock implements NavigationCubit {}

class MockMessageService extends Mock implements MessageService {}

class MockPlatformService extends Mock implements PlatformService {}

void main() {
  late MockSettings settings;
  late MockAuthBloc authBloc;
  late MockTagsBloc tagsBloc;
  late MockVersesBloc versesBloc;
  late MockTagsRepositoryHive tagsRepositoryHive;
  late MockDecksRepository decksRepository;
  late MockNavigationCubit navigationCubit;
  late MockSubscriptionUpdatesBloc subscriptionUpdatesBloc;
  late MockMessageService messageService;
  late MockPlatformService platformService;

  late TagEntity unpublishedTag;
  late TagEntity publishedTag;

  setUp(() {
    settings = MockSettings();
    when(() => settings.getBool(any())).thenReturn(false);
    when(() => settings.putBool(any(), any())).thenAnswer((_) async {});
    when(() => settings.listenable(keys: any(named: 'keys')))
        .thenReturn(ValueNotifier(MockBox()));
    I.registerSingleton<Settings>(settings);

    // Create tag entities after Settings is registered (Entity constructor
    // calls I<Settings>().deviceId when modifiedBy is not provided)
    unpublishedTag = TagEntity(
      'My Label',
      id: 10,
      accountId: 1,
      modified: 1000,
      modifiedBy: 1,
    );

    publishedTag = TagEntity(
      'Published Label',
      id: 20,
      accountId: 1,
      modified: 2000,
      modifiedBy: 1,
      published: true,
    );

    registerFallbackValue(
        TagEntity('', id: 0, accountId: 0, modified: 0, modifiedBy: 0));
    registerFallbackValue(
        const EntitiesUpdated<TagEntity>([], persist: false));
    registerFallbackValue(DeckEntity(id: 0, name: ''));

    final l10n = MockL10n();
    I.registerSingleton<L10n>(l10n);

    authBloc = MockAuthBloc();
    when(() => authBloc.stream).thenAnswer((_) => NeverStream());
    when(() => authBloc.state).thenReturn(
        const AccessRemote(accessToken: 'token', refreshToken: 'refresh'));
    I.registerSingleton<AuthBloc>(authBloc);

    tagsBloc = MockTagsBloc();
    when(() => tagsBloc.stream).thenAnswer((_) => NeverStream());

    versesBloc = MockVersesBloc();
    when(() => versesBloc.stream).thenAnswer((_) => NeverStream());
    when(() => versesBloc.state)
        .thenReturn(const EntitiesLoadSuccess<VerseEntity>([]));

    tagsRepositoryHive = MockTagsRepositoryHive();
    when(() => tagsRepositoryHive.update(any()))
        .thenAnswer((inv) async => inv.positionalArguments[0] as TagEntity);
    I.registerSingleton<EntitiesRepositoryHive<TagEntity>>(
        tagsRepositoryHive);

    decksRepository = MockDecksRepository();
    when(() => decksRepository.create(any()))
        .thenAnswer((inv) async => inv.positionalArguments[0] as DeckEntity);
    when(() => decksRepository.update(any()))
        .thenAnswer((inv) async => inv.positionalArguments[0] as DeckEntity);
    when(() => decksRepository.delete(any())).thenAnswer((_) async {});
    when(() => decksRepository.read(any(), accountId: any(named: 'accountId')))
        .thenAnswer((_) async => DeckEntity(
            id: 20,
            name: 'Published Label',
            description: 'A test collection for publishing'));
    I.registerSingleton<DecksRepository>(decksRepository);

    subscriptionUpdatesBloc = MockSubscriptionUpdatesBloc();
    when(() => subscriptionUpdatesBloc.stream)
        .thenAnswer((_) => NeverStream());
    when(() => subscriptionUpdatesBloc.state)
        .thenReturn(const SubscriptionUpdatesInitial());

    navigationCubit = MockNavigationCubit();
    I.registerSingleton<NavigationCubit>(navigationCubit);

    messageService = MockMessageService();
    I.registerSingleton<MessageService>(messageService);

    I.registerSingleton<TextFocus>(TextFocus());

    platformService = MockPlatformService();
    when(() => platformService.isWeb).thenReturn(false);
    I.registerSingleton<PlatformService>(platformService);
  });

  tearDown(() {
    I.reset();
  });

  Widget buildTagsScreen({List<TagEntity> tags = const []}) {
    when(() => tagsBloc.state)
        .thenReturn(EntitiesLoadSuccess<TagEntity>(tags));

    return MaterialApp(
      home: MultiBlocProvider(
        providers: [
          BlocProvider<TagsBloc>.value(value: tagsBloc),
          BlocProvider<VersesBloc>.value(value: versesBloc),
          BlocProvider<SubscriptionUpdatesBloc>.value(
              value: subscriptionUpdatesBloc),
        ],
        child: const TagsScreen(),
      ),
    );
  }

  group('Publish persistence to Hive', () {
    testWidgets('publish persists published=true to Hive',
        (tester) async {
      await tester.pumpWidget(buildTagsScreen(tags: [unpublishedTag]));
      await tester.pumpAndSettle();

      // Tap tag to show context menu
      await tester.tap(find.text('My Label'));
      await tester.pumpAndSettle();

      // Tap "Publish" menu item
      await tester.tap(find.text('Tag.publishCollection'));
      await tester.pumpAndSettle();

      // DeckPublishDialog should be visible
      expect(find.text('Deck.publish'), findsWidgets);

      // Fill the form: name (min 3 chars), description (min 10 chars)
      final textFields = find.byType(TextFormField);
      await tester.enterText(textFields.at(0), 'Test Collection Name');
      await tester.enterText(
          textFields.at(1), 'A test collection description for publishing');

      // Tap the publish button (public icon)
      await tester.tap(find.byIcon(Icons.public_rounded).last);
      await tester.pumpAndSettle();

      // Verify DecksRepository.create() was called
      verify(() => decksRepository.create(any())).called(1);

      // Verify Hive repository was called with published=true
      final captured =
          verify(() => tagsRepositoryHive.update(captureAny())).captured;
      expect(captured, hasLength(1));
      final persistedTag = captured.first as TagEntity;
      expect(persistedTag.id, unpublishedTag.id);
      expect(persistedTag.published, true);

      // Verify BLoC event was fired with persist: false
      verify(() => tagsBloc.add(any(
              that: isA<EntitiesUpdated<TagEntity>>()
                  .having((e) => e.persist, 'persist', false)
                  .having(
                      (e) => e.entities.first.published, 'published', true))))
          .called(1);
    });

    testWidgets('unpublish persists published=false to Hive',
        (tester) async {
      await tester.pumpWidget(buildTagsScreen(tags: [publishedTag]));
      await tester.pumpAndSettle();

      // Tap tag to show context menu
      await tester.tap(find.text('Published Label'));
      await tester.pumpAndSettle();

      // Tap "Unpublish" menu item
      await tester.tap(find.text('Tag.unpublishCollection'));
      await tester.pumpAndSettle();

      // ConfirmDialog should be visible
      expect(find.text('Deck.retract'), findsWidgets);

      // Tap the confirm button
      await tester.tap(find.text('DECK.RETRACT'));
      await tester.pumpAndSettle();

      // Verify DecksRepository.delete() was called
      verify(() => decksRepository.delete(any())).called(1);

      // Verify Hive repository was called with published=false
      final captured =
          verify(() => tagsRepositoryHive.update(captureAny())).captured;
      expect(captured, hasLength(1));
      final persistedTag = captured.first as TagEntity;
      expect(persistedTag.id, publishedTag.id);
      expect(persistedTag.published, false);

      // Verify BLoC event was fired with persist: false
      verify(() => tagsBloc.add(any(
              that: isA<EntitiesUpdated<TagEntity>>()
                  .having((e) => e.persist, 'persist', false)
                  .having(
                      (e) => e.entities.first.published, 'published', false))))
          .called(1);
    });

    testWidgets('update deck persists published=true to Hive',
        (tester) async {
      await tester.pumpWidget(buildTagsScreen(tags: [publishedTag]));
      await tester.pumpAndSettle();

      // Tap tag to show context menu
      await tester.tap(find.text('Published Label'));
      await tester.pumpAndSettle();

      // Tap "Update Deck" menu item
      await tester.tap(find.text('Tag.updateDeck'));
      await tester.pumpAndSettle();

      // DeckPublishDialog should be visible with existing deck data
      expect(find.text('Deck.publish'), findsWidgets);

      // Tap the publish/save button
      await tester.tap(find.byIcon(Icons.public_rounded).last);
      await tester.pumpAndSettle();

      // Verify DecksRepository.update() was called
      verify(() => decksRepository.update(any())).called(1);

      // Verify Hive repository was called with published=true
      final captured =
          verify(() => tagsRepositoryHive.update(captureAny())).captured;
      expect(captured, hasLength(1));
      final persistedTag = captured.first as TagEntity;
      expect(persistedTag.id, publishedTag.id);
      expect(persistedTag.published, true);
    });

    testWidgets('web platform skips Hive persistence', (tester) async {
      when(() => platformService.isWeb).thenReturn(true);

      await tester.pumpWidget(buildTagsScreen(tags: [unpublishedTag]));
      await tester.pumpAndSettle();

      // Tap tag to show context menu
      await tester.tap(find.text('My Label'));
      await tester.pumpAndSettle();

      // Tap "Publish" menu item
      await tester.tap(find.text('Tag.publishCollection'));
      await tester.pumpAndSettle();

      // Fill the form
      final textFields = find.byType(TextFormField);
      await tester.enterText(textFields.at(0), 'Test Collection Name');
      await tester.enterText(
          textFields.at(1), 'A test collection description for publishing');

      // Tap the publish button
      await tester.tap(find.byIcon(Icons.public_rounded).last);
      await tester.pumpAndSettle();

      // Verify DecksRepository.create() was called
      verify(() => decksRepository.create(any())).called(1);

      // Verify Hive repository was NOT called
      verifyNever(() => tagsRepositoryHive.update(any()));

      // Verify BLoC event was still fired
      verify(() => tagsBloc.add(any(
              that: isA<EntitiesUpdated<TagEntity>>()
                  .having((e) => e.persist, 'persist', false)
                  .having(
                      (e) => e.entities.first.published, 'published', true))))
          .called(1);
    });
  });

}
