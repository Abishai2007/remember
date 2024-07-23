import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/blocs/current_account/current_account.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/util/verse_util.dart';
import 'package:repository/repository.dart';

class MockSettings extends Mock implements Settings {}

class MockCurrentAccount extends Mock implements CurrentAccount {}

class MockAuthBloc extends Mock implements AuthBloc {}

void main() {
  group('VerseUtil', () {
    final koreanBooks = {
      "요한": Book("요한", 57, "요한복음", "요한복음"),
      "루가": Book("루가", 56, "누가복음", "누가복음"),
      "1요한": Book("1요한", 76, "요한1서", "요한1서"),
      "2요한": Book("1요한", 77, "요한2서", "요한2서"),
      "묵시": Book("묵시", 80, "요한계시록", "요한계시록"),
    };

    setUpAll(() {});

    test('Korean book with chapter should be ranked', () async {
      expect(VerseUtil.rank("루가1", koreanBooks), 56001000);
      expect(VerseUtil.rank("요한1", koreanBooks), 57001000);
      expect(VerseUtil.rank("요한복음1", koreanBooks), 57001000);
      expect(VerseUtil.rank("1요한1", koreanBooks), 76001000);
      expect(VerseUtil.rank("요한1서1", koreanBooks), 76001000);
    });

    test('Korean book with chapter and verse should be ranked', () async {
      expect(VerseUtil.rank("루가1:1", koreanBooks), 56001001);
      expect(VerseUtil.rank("요한1:1", koreanBooks), 57001001);
      expect(VerseUtil.rank("요한복음1:1", koreanBooks), 57001001);
      expect(VerseUtil.rank("1요한1:1", koreanBooks), 76001001);
      expect(VerseUtil.rank("요한1서1:1", koreanBooks), 76001001);
    });

  });
}
