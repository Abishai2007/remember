import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:remem_me/bloc/overview_bloc.dart';
import 'package:remem_me/bloc/preference_bloc.dart';
import 'package:remem_me/bloc/replication_bloc.dart';
import 'package:remem_me/database/database.dart';
import 'package:remem_me/repository/deck_repository.dart';
import 'package:remem_me/repository/score_repository.dart';
import 'package:remem_me/repository/tag_repository.dart';
import 'package:remem_me/repository/verse_repository.dart';
import 'package:remem_me/util/const.dart';
import 'package:remem_me/util/date.dart';

class MockVerseRepository extends Mock implements VerseRepository {}
class MockDeckRepository extends Mock implements DeckRepository {}
class MockTagRepository extends Mock implements TagRepository {}
class MockScoreRepository extends Mock implements ScoreRepository {}
class MockPreferenceBloc extends Mock implements PreferenceBloc {}
class MockReplicationBloc extends Mock implements ReplicationBloc {}

/// Tests overview bloc by examining state and behaviour
void main() {
  MockScoreRepository mockScoreRepository;

  final MockVerseRepository mockVerseRepository = MockVerseRepository();
  final MockDeckRepository mockDeckRepository = MockDeckRepository();
  final MockTagRepository mockTagRepository = MockTagRepository();
  final MockPreferenceBloc mockPrefs = MockPreferenceBloc();
  final MockReplicationBloc mockReplication = MockReplicationBloc();
  when(mockVerseRepository.update(any)).thenAnswer((_) => Future.value(true));
  when(mockPrefs.getInt('prefInstallationTime')).thenAnswer((_) => 1);
  final OverviewBloc overviewBloc = OverviewBloc(mockVerseRepository, mockDeckRepository, mockTagRepository, mockScoreRepository, mockPrefs, mockReplication);
  final Verse template = Verse(id: '1', reference: null, deckId: null, passage: null, deleted: null, modified: null);

  setUp(() async {
    await overviewBloc.init();
  });

  tearDown(() {
    clearInteractions(mockVerseRepository);
  });

  test('commit', () async {
    await overviewBloc.commit(template.copyWith(id: '1'));
    final verified = verify(mockVerseRepository.update(captureAny));
    final Verse captured = verified.captured.single;
    expect(captured.dueOn, isA<String>());
    expect(captured.committedOn, isA<String>());
    expect(captured.recalledOn, isNull);
    verified.called(1); // todo: fix
  });

  test('restart', () async {
    final result = await overviewBloc.restart(template.copyWith(id: '1', level: 3));
    final verified = verify(mockVerseRepository.update(captureAny));
    final Verse captured = verified.captured.single;
    expect(DateUtil.parse(captured.dueOn).millisecondsSinceEpoch,
        lessThanOrEqualTo(DateTime
            .now()
            .millisecondsSinceEpoch));
    expect(result, isTrue);
    expect(captured.level, equals(0));
    verified.called(1); // todo: fix
  });

  test('recall', () async {
    await overviewBloc.recall(template.copyWith(id: '1', level: 0));
    final verified = verify(mockVerseRepository.update(captureAny));
    final Verse captured = verified.captured.single;
    expect(DateUtil.parse(captured.dueOn).millisecondsSinceEpoch,
        equals(DateUtil.parse(captured.recalledOn).millisecondsSinceEpoch + MS_PER_DAY));
    expect(DateUtil.parse(captured.recalledOn).millisecondsSinceEpoch,
        lessThanOrEqualTo(DateTime
            .now()
            .millisecondsSinceEpoch));
    expect(captured.level, equals(1));
    verified.called(1);
  });

  test('moveToDue', () async {
    final recalledOn = DateUtil.format(DateTime.now().subtract(Duration(days: 1)));
    final dueOn = DateUtil.format(DateTime.now().add(Duration(days: 1)));
    final committedOn = DateUtil.format(DateTime.now().subtract(Duration(days: 2)));
    Verse verse = template.copyWith(
        id: '1', recalledOn: recalledOn, dueOn: dueOn, committedOn: committedOn);
    await overviewBloc.moveToDue(verse);
    final verified = verify(mockVerseRepository.update(captureAny));
    final Verse captured = verified.captured.single;
    expect(DateUtil.parse(captured.dueOn).millisecondsSinceEpoch, lessThanOrEqualTo(DateTime
        .now()
        .millisecondsSinceEpoch));
    expect(captured.recalledOn, recalledOn);
    expect(captured.committedOn, committedOn);
    verified.called(1); // todo: fix
  });

  test('moveToNew', () async {
    final recalledOn = DateUtil.format(DateTime.now().subtract(Duration(days: 1)));
    final dueOn = DateUtil.format(DateTime.now().add(Duration(days: 1)));
    final committedOn = DateUtil.format(DateTime.now().subtract(Duration(days: 2)));
    Verse verse = template.copyWith(
        id: '1', recalledOn: recalledOn, dueOn: dueOn, committedOn: committedOn);
    await overviewBloc.moveToNew(verse);
    final verified = verify(mockVerseRepository.update(captureAny));
    final Verse captured = verified.captured.single;
    expect(captured.dueOn, isNull);
    expect(captured.committedOn, isNull);
    verified.called(1);
  });

}
