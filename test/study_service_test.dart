import 'package:remem_me/models/study/study.dart';
import 'package:remem_me/services/study_service.dart';
import 'package:test/test.dart';

const isOutOfWordsException = TypeMatcher<OutOfWordsException>();

const _testLines = [
  ['one'],
  ['two', 'three'],
  ['four', 'five', 'six'],
];

void main() {
  group('ByLine', () {
    test('Should advance to first word', () {
      Pos result = StudyService().advanceByWord(_testLines, Pos(0, -1));
      expect(result, Pos(0, 0));
    });

    test('Should advance to last word', () {
      Pos result = StudyService().advanceByWord(_testLines, Pos(2, 1));
      expect(result, Pos(2, 2));
    });

    test('Should advance to next line', () {
      Pos result = StudyService().advanceByWord(_testLines, Pos(1, 1));
      expect(result, Pos(2, 0));
    });

    test('Advancing by word should throw exception', () {
      expect(() => StudyService().advanceByWord(_testLines, Pos(2, 2)),
          throwsA(isOutOfWordsException));
    });

    test('Should advance to end of line', () {
      Pos result = StudyService().advanceByLine(_testLines, Pos(1, 1));
      expect(result, Pos(2, 0));
    });

    test('Should advance to last line', () {
      Pos result = StudyService().advanceByLine(_testLines, Pos(1, 1));
      expect(result, Pos(2, 0));
    });

    test('Advancing by line should throw exception', () {
      expect(() => StudyService().advanceByLine(_testLines, Pos(2, 0)),
          throwsA(isOutOfWordsException));
    });
  });
}
