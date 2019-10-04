import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:remem_me/bloc/overview_bloc.dart';
import 'package:remem_me/bloc/preference_bloc.dart';
import 'package:remem_me/model/verse.dart';
import 'package:remem_me/repository/verse_repository.dart';
import 'package:remem_me/util/const.dart';

class MockVerseRepository extends Mock implements VerseRepository {}
class MockPreferenceBloc extends Mock implements PreferenceBloc {}

/// Tests overview bloc by examining state and behaviour
void main() {
  OverviewBloc overviewBloc;
  MockVerseRepository mockRepository;
  MockPreferenceBloc mockPrefs;

  setUp(() {
    mockRepository = MockVerseRepository();
    mockPrefs = MockPreferenceBloc();
    when(mockRepository.update(any)).thenAnswer((_) => Future.value(1));
    when(mockRepository.isEmpty()).thenAnswer((_) => Future.value(false));
    overviewBloc = OverviewBloc(mockRepository, mockPrefs);
  });

  test('commit', () async {
    Verse verse = Verse(id: 1);
    await overviewBloc.commit(verse);
    expect(verse.dueOn, isA<DateTime>());
    expect(verse.committedOn, isA<DateTime>());
    expect(verse.reviewedOn, isNull);
    verify(mockRepository.update(any)).called(1);
    verify(mockRepository.isEmpty()).called(1);
  });

  test('relearn', () async {
    Verse verse = Verse(id: 1, level: 3);
    await overviewBloc.relearn(verse);
    expect(verse.dueOn.millisecondsSinceEpoch,
        lessThanOrEqualTo(DateTime
            .now()
            .millisecondsSinceEpoch));
    expect(verse.reviewedOn, equals(verse.dueOn));
    expect(verse.level, equals(0));
    verify(mockRepository.update(any)).called(1);
    verify(mockRepository.isEmpty()).called(1);
  });

  test('remember', () async {
    Verse verse = Verse(id: 1, level: 0);
    await overviewBloc.remember(verse);
    expect(verse.dueOn.millisecondsSinceEpoch,
        equals(verse.reviewedOn.millisecondsSinceEpoch + MS_PER_DAY));
    expect(verse.reviewedOn.millisecondsSinceEpoch,
        lessThanOrEqualTo(DateTime
            .now()
            .millisecondsSinceEpoch));
    expect(verse.level, equals(1));
    verify(mockRepository.update(any)).called(1);
    verify(mockRepository.isEmpty()).called(1);
  });

  test('moveToDue', () async {
    final reviewedOn = DateTime.now().subtract(Duration(days: 1));
    final dueOn = DateTime.now().add(Duration(days: 1));
    final committedOn = DateTime.now().subtract(Duration(days: 2));
    Verse verse = Verse(
        id: 1, reviewedOn: reviewedOn, dueOn: dueOn, committedOn: committedOn);
    await overviewBloc.moveToDue(verse);
    expect(verse.dueOn.millisecondsSinceEpoch, lessThanOrEqualTo(DateTime
        .now()
        .millisecondsSinceEpoch));
    expect(verse.reviewedOn, reviewedOn);
    expect(verse.committedOn, committedOn);
    verify(mockRepository.update(any)).called(1);
    verify(mockRepository.isEmpty()).called(1);
  });

  test('moveToNew', () async {
    final reviewedOn = DateTime.now().subtract(Duration(days: 1));
    final dueOn = DateTime.now().add(Duration(days: 1));
    final committedOn = DateTime.now().subtract(Duration(days: 2));
    Verse verse = Verse(
        id: 1, reviewedOn: reviewedOn, dueOn: dueOn, committedOn: committedOn);
    await overviewBloc.moveToNew(verse);
    expect(verse.dueOn, isNull);
    expect(verse.reviewedOn, isNull);
    expect(verse.committedOn, isNull);
    verify(mockRepository.update(any)).called(1);
    verify(mockRepository.isEmpty()).called(1);
  });

}
