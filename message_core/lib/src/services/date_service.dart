import 'package:stream_transform/stream_transform.dart';
import 'package:intl/intl.dart';


class DateService {
  static final _instance = DateService._internal();
  static final _iso = DateFormat("yyyy-MM-dd");

  late Stream<DateTime> _todayStream;
  late Stream<int> _minuteStream;
  DateTime _today = _todayWithOffset();
  int _minute = _minuteWithOffset();

  factory DateService() {
    return _instance;
  }

  static DateTime _todayWithOffset() =>
      atStartOfDay(DateTime
          .now()
          .subtract(Duration(hours: 2)));

  static int _minuteWithOffset() =>
      atStartOfMinute(DateTime
          .now()
          .subtract(Duration(seconds: 20))).minute;

  DateService._internal() {
    _todayStream = _createTodayStream();
    _minuteStream = _createMinuteStream();
  }

  static DateTime atStartOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  static DateTime atStartOfMinute(DateTime date) {
    return DateTime(date.year, date.month, date.day, date.hour, date.minute);
  }

  /// Today's date with an offset of 2h
  DateTime get today => _today;

  /// The current minute with an offset of 20s
  int get minute => _minute;

  /// Emits today's date with an offset of 2h at 2am
  Stream<DateTime> get todayStream => _todayStream;

  /// Emits the current minute 20 seconds late
  Stream<int> get minuteStream => _minuteStream;

  Stream<DateTime> _createTodayStream() =>
      Stream<DateTime>.periodic(
          const Duration(minutes: 30), (_) => _todayWithOffset())
          .distinct()
          .skip(1)  // prevent event at startup (prev == null)
          .tap((today) => _today = today)
          .asBroadcastStream();

  Stream<int> _createMinuteStream() =>
      Stream<int>.periodic(
          const Duration(seconds: 1), (_) => _minuteWithOffset())
          .distinct()
          .skip(1)
          .tap((minute) => _minute = minute)
          .asBroadcastStream();

  int now() {
    return DateTime.now().millisecondsSinceEpoch;
  }

  DateTime parse(String dateString) {
    return DateTime.parse(dateString);
  }

  int daysFromToday(DateTime date) {
    return date.difference(today).inDays;
  }

  String formatIso(DateTime date) {
    return _iso.format(date);
  }

  String format2Lines(DateTime date) {
    return date.toString();
  }
}
