import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:remem_me/bloc/overview_bloc.dart';
import 'package:remem_me/repository/verse_repository.dart';


class MockVerseRepository extends Mock implements Repository {}

void main() {
  OverviewBloc overviewBloc;
  MockVerseRepository verseRepository;

  setUp(() {
    verseRepository = MockVerseRepository();
    overviewBloc = OverviewBloc(verseRepository);
  });

  test('sanity check', () {
    expect(overviewBloc.currentList$, isNotNull);
  });

}