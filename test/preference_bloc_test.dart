import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:remem_me/bloc/preference_bloc.dart';
import 'package:remem_me/database/database.dart';
import 'package:remem_me/repository/preference_repository.dart';
import 'package:remem_me/util/const.dart';

class MockPreferenceRepository extends Mock implements PreferenceRepository {}

/// Tests overview bloc by examining state and behaviour
void main() {
  final MockPreferenceRepository mockPreferenceRepository = MockPreferenceRepository();
  final Preference template = Preference(id: '1', key: null, type: PREF_STRING, value: null, deckId: '1', parentId: null, deleted: null, modified: null);
  when(mockPreferenceRepository.all()).thenAnswer((_) => Future.value([
    template.copyWith(id: '2', key: 'prefTest2', value: 'String 2'),
    template.copyWith(id: '4', key: 'prefTest3', value: 'String 3'),
    template.copyWith(id: '6', key: 'prefTest6', value: 'String 6'),
    template.copyWith(id: '7', key: 'prefDeck', value: 'Deck1'),
    template.copyWith(id: '8', key: 'prefDeck', value: 'Deck2', deckId: '2'),
    template.copyWith(id: '5', key: 'prefTest5', value: 'String 5'),
    template.copyWith(id: '3', key: 'prefTest3', value: 'String 3'),
    template.copyWith(id: '11', key: 'prefInt', value: '2'),
    template.copyWith(id: '12', key: 'prefDouble', value: '2.0'),
    template.copyWith(id: '13', key: 'prefHidden', value: 'Hidden'),
    template.copyWith(id: '14', key: 'prefGroup', value: 'Group'),
    template.copyWith(id: '15', key: 'prefCurrentDeck', value: 'Deck1'),
  ]));
  final PreferenceBloc prefs = PreferenceBloc(mockPreferenceRepository);


  setUp(() async {
//    await overviewBloc.init();
  });

  tearDown(() {
    clearInteractions(mockPreferenceRepository);
  });

  test('accessors return value', () async {
    await prefs.loadPreferences();
    final verified = verify(mockPreferenceRepository.all());
    verified.called(1);
    expect(prefs.getString('prefTest2'), equals('String 2'));
    expect(prefs.getInt('prefInt'), equals(2));
    expect(prefs.getDouble('prefDouble'), equals(2.0));
    expect(prefs.getString('prefDeck', '2'), equals('Deck2'));
  });

  test('streams', () async {
    expect(prefs.getString$('prefTest2'), emitsInOrder([
      'String 2',
    ]));
    expect(prefs.getString$('prefDeck', '2'), emitsInOrder([
      'Deck2',
    ]));
  });

}
