import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:remem_me/l10n.dart';
import 'package:remem_me/util/date.dart';

class MockL10ns extends Mock implements L10ns {}

/// Tests overview bloc by examining state and behaviour
void main() {
  MockL10ns mockL10ns;
  FromToday fromToday;
  DateTime today;

  setUp(() {
    mockL10ns = MockL10ns();
    when(mockL10ns.translate(any)).thenAnswer((_) => 'translation');
    today = DateTime.now().subtract(Duration(hours: 2));
    today = DateTime(today.year, today.month, today.day);
    fromToday = FromToday(mockL10ns);
  });

  tearDown(() {
    reset(mockL10ns);
  });

  test('today', () async {
    DateTime dt = DateTime(today.year, today.month, today.day, 23, 59, 59);
    fromToday.format(DateUtil.format(dt));
    expect(verify(mockL10ns.translate(captureAny)).captured, ['today']);
    dt = DateTime(today.year, today.month, today.day + 1, 1, 59, 59);
    fromToday.format(DateUtil.format(dt));
    expect(verify(mockL10ns.translate(captureAny)).captured, ['today']);
  });

  test('tomorrow', () async {
    DateTime dt = DateTime(today.year, today.month, today.day + 1, 2);
    fromToday.format(DateUtil.format(dt));
    expect(verify(mockL10ns.translate(captureAny)).captured, ['tomorrow']);
    dt = DateTime(today.year, today.month, today.day + 2, 1, 59, 59);
    fromToday.format(DateUtil.format(dt));
    expect(verify(mockL10ns.translate(captureAny)).captured, ['tomorrow']);
  });

  test('yesterday', () async {
    DateTime dt = DateTime(today.year, today.month, today.day - 1, 2);
    fromToday.format(DateUtil.format(dt));
    expect(verify(mockL10ns.translate(captureAny)).captured, ['yesterday']);
    dt = DateTime(today.year, today.month, today.day, 1, 59, 59);
    fromToday.format(DateUtil.format(dt));
    expect(verify(mockL10ns.translate(captureAny)).captured, ['yesterday']);
  });

  test('inDays', () async {
    DateTime dt = DateTime(today.year, today.month, today.day + 5, 14);
    fromToday.format(DateUtil.format(dt));
    expect(verify(mockL10ns.translate(captureAny, captureAny)).captured, ['inDays', ['5']]);
    dt = DateTime(today.year, today.month, today.day + 5, 1);
    fromToday.format(DateUtil.format(dt));
    expect(verify(mockL10ns.translate(captureAny, captureAny)).captured, ['inDays', ['4']]);
  });

  test('forDays', () async {
    DateTime dt = DateTime(today.year, today.month, today.day - 5, 14);
    fromToday.format(DateUtil.format(dt));
    expect(verify(mockL10ns.translate(captureAny, captureAny)).captured, ['forDays', ['5']]);
    dt = DateTime(today.year, today.month, today.day - 5, 1, 59, 59);
    fromToday.format(DateUtil.format(dt));
    expect(verify(mockL10ns.translate(captureAny, captureAny)).captured, ['forDays', ['6']]);
  });

  test('toDays1', () {
    DateTime dt = DateTime(2022, 2, 2, 1, 15);
    int result = DateUtil.toDays(dt);
    expect(result, equals(7701));
  });

  test('toDays2', () {
    DateTime dt = DateTime(2022, 2, 2, 3, 15);
    int result = DateUtil.toDays(dt);
    expect(result, equals(7702));
  });

  test('toDays3', () {
    DateTime dt = DateTime(2022, 2, 2, 23, 30);
    int result = DateUtil.toDays(dt);
    expect(result, equals(7702));
  });

  test('toDays4', () {
    DateTime dt = DateTime(2022, 2, 3, 0, 30);
    int result = DateUtil.toDays(dt);
    expect(result, equals(7702));
  });




}
