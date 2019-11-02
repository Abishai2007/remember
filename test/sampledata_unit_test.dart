import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:remem_me/bloc/bloc_provider.dart';
import 'package:remem_me/bloc/overview_bloc.dart';
import 'package:remem_me/bloc/preference_bloc.dart';
import 'package:remem_me/l10n.dart';
import 'package:remem_me/model/collection.dart';
import 'package:remem_me/model/verse.dart';
import 'package:remem_me/repository/collection_repository.dart';
import 'package:remem_me/repository/label_repository.dart';
import 'package:remem_me/repository/score_repository.dart';
import 'package:remem_me/repository/verse_repository.dart';
import 'package:remem_me/ui/overview_page.dart';

class MockVerseRepository extends Mock implements VerseRepository {}

class MockCollectionRepository extends Mock implements CollectionRepository {}
class MockLabelRepository extends Mock implements LabelRepository {}
class MockScoreRepository extends Mock implements ScoreRepository {}
class MockPreferenceBloc extends Mock implements PreferenceBloc {}

void main() {
  OverviewBloc overviewBloc;
  MockVerseRepository mockVerseRepository;
  MockCollectionRepository mockCollectionRepository;
  MockLabelRepository mockLabelRepository;
  MockScoreRepository mockScoreRepository;
  MockPreferenceBloc mockPrefs;

  setUp(() async {
    // Mock database calls
    mockVerseRepository = MockVerseRepository();
    mockCollectionRepository = MockCollectionRepository();
    mockLabelRepository = MockLabelRepository();
    mockScoreRepository = MockScoreRepository();
    mockPrefs = MockPreferenceBloc();
    when(mockCollectionRepository.read(any))
        .thenAnswer((_) => Future.value(Collection(title: 'MyVerses')));
    when(mockVerseRepository.update(any)).thenAnswer((_) => Future.value(1));
    when(mockVerseRepository.filter(any)).thenAnswer((_) => Future.value([
          Verse(
              collectionId: 1,
              reference: "Genesis 39:20-21",
              source: "ESV",
              topic: "The Lord Being with You",
              passage: "")
        ]));
    when(mockPrefs.getInt(any)).thenAnswer((_) => 1);
    overviewBloc =
        OverviewBloc(mockVerseRepository, mockCollectionRepository, mockLabelRepository, mockScoreRepository, mockPrefs);
    await overviewBloc.init();
  });

  // Define a test. The TestWidgets function also provides a WidgetTester
  // to work with. The WidgetTester allows building and interacting
  // with widgets in the test environment.
  testWidgets('OverviewPage New-tab has default title, verses and icon',
      (WidgetTester tester) async {
    // Create the widget by telling the tester to build it.
    // Several parent widgets necessary for testing a widget outside of MaterialApp
    // cf. https://github.com/flutter/flutter/issues/11859
    await tester.pumpWidget(BlocProvider(
        bloc: overviewBloc,
        child: new MediaQuery(
            data: new MediaQueryData(),
            child: Localizations(
                delegates: [
                  L10ns.delegate,
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                ],
                locale: Locale('en'),
                child: Overlay(initialEntries: <OverlayEntry>[
                  OverlayEntry(
                    opaque: false,
                    maintainState: true,
                    builder: (BuildContext _) => OverviewPage(),
                  )
                ])))));

    await tester.pumpAndSettle();

    final sampleCollectionName = find.text('MyVerses');
    final firstVerseReference = find.text('Genesis 39:20-21');
    final firstVerseSource = find.text('ESV');
    final firstVerseTopic = find.text('The Lord Being with You');
    //final secondVerseReference = find.text('Isaiah 66:12-13');
    //final secondVerseSource = find.text('ESV'); //TODO: is identical to firstVerseSource, change second verse in sample data to have a difference?
    //final secondVerseTopic = find.text('Motherly Comfort');
    final textAndNumberOfNewVerses = find.text('New 1'); //TODO: should be New 5?
    final textAndNumberOfDueVerses = find.text('Due 0');
    final textAndNumberOfKnownVerses = find.text('Known 0');
    final iconAdd = find.byIcon(Icons.add);

    expect(sampleCollectionName, findsOneWidget);
    expect(firstVerseReference, findsOneWidget);
    expect(firstVerseSource, findsOneWidget);
    expect(firstVerseTopic, findsOneWidget);
    //expect(secondVerseReference, findsOneWidget);
    //expect(secondVerseSource, findsOneWidget);
    //expect(secondVerseTopic, findsOneWidget);
    expect(textAndNumberOfNewVerses, findsOneWidget);
    expect(textAndNumberOfDueVerses, findsOneWidget);
    expect(textAndNumberOfKnownVerses, findsOneWidget);
    expect(iconAdd, findsOneWidget);
  });
}
