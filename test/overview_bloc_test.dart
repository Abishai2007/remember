import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:remem_me/bloc/overview_bloc.dart';
import 'package:remem_me/model/verse.dart';
import 'package:remem_me/repository/verse_repository.dart';
import 'package:remem_me/util/const.dart';

class MockVerseRepository extends Mock implements Repository {}

void main() {
  OverviewBloc overviewBloc;
  MockVerseRepository verseRepository;

  setUp(() {
    verseRepository = MockVerseRepository();
    overviewBloc = OverviewBloc(verseRepository);
  });

  test('commit', () async {
    Verse verse = Verse(id: 1);
    when(verseRepository.updateVerse(verse))
        .thenAnswer((_) => Future.value(verse.id));
    await overviewBloc.commit(verse);
    expect(verse.dueOn, isA<DateTime>());
    expect(verse.committedOn, isA<DateTime>());
    expect(verse.reviewedOn, isNull);
  });

  test('relearn', () async {
    Verse verse = Verse(id: 1, level: 3);
    when(verseRepository.updateVerse(verse))
        .thenAnswer((_) => Future.value(verse.id));
    await overviewBloc.relearn(verse);
    expect(verse.dueOn.millisecondsSinceEpoch,
        lessThanOrEqualTo(DateTime.now().millisecondsSinceEpoch));
    expect(verse.reviewedOn, equals(verse.dueOn));
    expect(verse.level, equals(0));
  });

  test('remember', () async {
    Verse verse = Verse(id: 1, level: 0);
    when(verseRepository.updateVerse(verse))
        .thenAnswer((_) => Future.value(verse.id));
    await overviewBloc.remember(verse);
    expect(verse.dueOn.millisecondsSinceEpoch,
        equals(verse.reviewedOn.millisecondsSinceEpoch + MS_PER_DAY));
    expect(verse.reviewedOn.millisecondsSinceEpoch,
        lessThanOrEqualTo(DateTime.now().millisecondsSinceEpoch));
    expect(verse.level, equals(1));
  });
}
