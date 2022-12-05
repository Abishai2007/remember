import 'package:app_core/app_core.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'package:repository/repository.dart';
import 'package:rxdart/rxdart.dart';
import 'package:test/test.dart';
import 'package:bloc_test/bloc_test.dart';

class MockSettings extends Mock implements Settings {}

class MockCurrentAccount extends Mock implements CurrentAccount {}

class MockVersesBloc extends Mock implements VersesBloc {}

class MockTagsBloc extends Mock implements TagsBloc {}

void main() {
  group('TaggedVersesBloc', () {
    late TaggedVersesBloc taggedVersesBloc;
    late List<VerseEntity> testVerses;
    late List<TagEntity> testTags;

    setUpAll(() {
      // final currentAccount = MockCurrentAccount();
      di.registerSingleton<CurrentAccount>(CurrentAccount());
      final settings = MockSettings();
      when(() => settings.deviceId).thenReturn(0);
      di.registerSingleton<Settings>(settings);

      testVerses = [
        VerseEntity('ref3', 'pas3', id: 3, modified: 0, accountId: 1),
        VerseEntity('ref1', 'pas1',
            id: 1, modified: 0, accountId: 1, tags: {1: null}),
        VerseEntity('ref2', 'pas2',
            id: 2, modified: 0, accountId: 1, tags: {2: null}),
      ];
      final versesBloc = MockVersesBloc();
      when(() => versesBloc.stream).thenAnswer((_) => NeverStream());
      when(() => versesBloc.state).thenReturn(EntitiesLoadSuccess(testVerses));
      di.registerSingleton<VersesBloc>(versesBloc);

      testTags = [
        TagEntity('tag1', id: 1, modified: 0, accountId: 1, included: false),
        TagEntity('tag2', id: 2, modified: 0, accountId: 1, included: true),
      ];
      final tagsBloc = MockTagsBloc();
      when(() => tagsBloc.stream).thenAnswer((_) => NeverStream());
      when(() => tagsBloc.state).thenReturn(EntitiesLoadSuccess(testTags));
      di.registerSingleton<TagsBloc>(tagsBloc);
    });

    setUp(() {
      taggedVersesBloc = TaggedVersesBloc();
    });

/*    test('initial state is InitialTaggedVersesState', () {
      expectAsync0(taggedVersesBloc.state, InitialTaggedVersesState());
    });*/

    blocTest<TaggedVersesBloc, TaggedVersesState>(
      'emits [TaggedVersesInProgress()] when TaggedVersesReloaded is added',
      build: () => taggedVersesBloc,
      act: (bloc) => bloc.add(TaggedVersesReloaded()),
      expect: () => [
        TaggedVersesSuccess(
          verses: [
            Verse('ref3', 'pas3',
                id: 3, modified: 0, accountId: 1),
            Verse('ref1', 'pas1',
                id: 1, modified: 0, accountId: 1, tags: {1: 'tag1'}),
            Verse('ref2', 'pas2',
                id: 2, modified: 0, accountId: 1, tags: {2: 'tag2'}),
          ],
          tags: testTags.map((t) => Tag.fromEntity(t)).toList(),
        ),
        TaggedVersesInProgress()
      ],
    );
  });
}
