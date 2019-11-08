import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:remem_me/bloc/overview_bloc.dart';
import 'package:remem_me/bloc/preference_bloc.dart';
import 'package:remem_me/model/verse.dart';
import 'package:remem_me/repository/collection_repository.dart';
import 'package:remem_me/repository/label_repository.dart';
import 'package:remem_me/repository/score_repository.dart';
import 'package:remem_me/repository/verse_repository.dart';
import 'package:remem_me/util/const.dart';

class MockVerseRepository extends Mock implements VerseRepository {}
class MockCollectionRepository extends Mock implements CollectionRepository {}
class MockLabelRepository extends Mock implements LabelRepository {}
class MockScoreRepository extends Mock implements ScoreRepository {}
class MockPreferenceBloc extends Mock implements PreferenceBloc {}

/// Tests overview bloc by examining state and behaviour
void main() {
  OverviewBloc overviewBloc;
  MockVerseRepository mockVerseRepository;
  MockCollectionRepository mockCollectionRepository;
  MockLabelRepository mockLabelRepository;
  MockScoreRepository mockScoreRepository;
  MockPreferenceBloc mockPrefs;

  setUp(() async {
    mockVerseRepository = MockVerseRepository();
    mockCollectionRepository = MockCollectionRepository();
    mockLabelRepository = MockLabelRepository();
    mockPrefs = MockPreferenceBloc();
    when(mockVerseRepository.update(any)).thenAnswer((_) => Future.value(1));
    when(mockPrefs.getInt('prefInstallationTime')).thenAnswer((_) => 1);
    overviewBloc = OverviewBloc(mockVerseRepository, mockCollectionRepository, mockLabelRepository, mockScoreRepository, mockPrefs);
    await overviewBloc.init();
  });

  test('commit', () async {
    Verse verse = Verse(id: 1);
    await overviewBloc.commit(verse);
    expect(verse.dueOn, isA<DateTime>());
    expect(verse.committedOn, isA<DateTime>());
    expect(verse.recalledOn, isNull);
    //verify(mockVerseRepository.update(any)).called(1); // todo: fix
  });

  test('relearn', () async {
    Verse verse = Verse(id: 1, level: 3);
    int result = await overviewBloc.relearn(verse);
    expect(verse.dueOn.millisecondsSinceEpoch,
        lessThanOrEqualTo(DateTime
            .now()
            .millisecondsSinceEpoch));
    expect(result, equals(1));
    expect(verse.recalledOn, equals(verse.dueOn));
    expect(verse.level, equals(0));
    //verify(mockVerseRepository.update(any)).called(1); // todo: fix
  });

  test('remember', () async {
    Verse verse = Verse(id: 1, level: 0);
    await overviewBloc.remember(verse);
    expect(verse.dueOn.millisecondsSinceEpoch,
        equals(verse.recalledOn.millisecondsSinceEpoch + MS_PER_DAY));
    expect(verse.recalledOn.millisecondsSinceEpoch,
        lessThanOrEqualTo(DateTime
            .now()
            .millisecondsSinceEpoch));
    expect(verse.level, equals(1));
    //verify(mockVerseRepository.update(any)).called(1); // todo: fix
  });

  test('moveToDue', () async {
    final recalledOn = DateTime.now().subtract(Duration(days: 1));
    final dueOn = DateTime.now().add(Duration(days: 1));
    final committedOn = DateTime.now().subtract(Duration(days: 2));
    Verse verse = Verse(
        id: 1, recalledOn: recalledOn, dueOn: dueOn, committedOn: committedOn);
    await overviewBloc.moveToDue(verse);
    expect(verse.dueOn.millisecondsSinceEpoch, lessThanOrEqualTo(DateTime
        .now()
        .millisecondsSinceEpoch));
    expect(verse.recalledOn, recalledOn);
    expect(verse.committedOn, committedOn);
    //verify(mockVerseRepository.update(any)).called(1); // todo: fix
  });

  test('moveToNew', () async {
    final recalledOn = DateTime.now().subtract(Duration(days: 1));
    final dueOn = DateTime.now().add(Duration(days: 1));
    final committedOn = DateTime.now().subtract(Duration(days: 2));
    Verse verse = Verse(
        id: 1, recalledOn: recalledOn, dueOn: dueOn, committedOn: committedOn);
    await overviewBloc.moveToNew(verse);
    expect(verse.dueOn, isNull);
    expect(verse.recalledOn, isNull);
    expect(verse.committedOn, isNull);
    //verify(mockVerseRepository.update(any)).called(1); // todo: fix
  });

}
