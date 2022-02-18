import 'package:stream_transform/stream_transform.dart';
import 'package:time_machine/time_machine.dart';
import 'package:time_machine/time_machine_text_patterns.dart';

class DateService {
  static final DateService _instance = DateService._internal();
  late Stream<LocalDate> _todayStream;
  late Stream<int> _minuteStream;
  LocalDate _today = _todayWithOffset();
  int _minute = _minuteWithOffset();

  factory DateService() {
    return _instance;
  }

  static _todayWithOffset() =>
      LocalDateTime
          .now()
          .subtractHours(2)
          .calendarDate;

  static _minuteWithOffset() =>
      LocalDateTime
          .now()
          .subtractSeconds(20)
          .clockTime
          .minuteOfHour;

  DateService._internal() {
    _todayStream = _createDateStream();
    _minuteStream = _createMinuteStream();
  }

  /// Today's date with an offset of 2h
  LocalDate get today => _today;

  /// The current minute with an offset of 20s
  int get minute => _minute;

  /// Emits today's date with an offset of 2h at 2am
  Stream<LocalDate> get todayStream => _todayStream;

  /// Emits the current minute 20 seconds late
  Stream<int> get minuteStream => _minuteStream;

  Stream<LocalDate> _createDateStream() =>
      Stream<LocalDate>.periodic(
          const Duration(minutes: 1), (_) => _todayWithOffset())
          .distinct()
          .tap((today) => _today = today)
          .asBroadcastStream();

  Stream<int> _createMinuteStream() =>
      Stream<int>.periodic(
          const Duration(seconds: 1), (_) => _minuteWithOffset())
          .distinct()
          .tap((minute) => _minute = minute)
          .asBroadcastStream();

  int now() {
    print('DateTime: ${DateTime
        .now()
        .millisecondsSinceEpoch}, Instant: ${Instant
        .now()
        .epochMilliseconds}');
    return Instant.now().epochMilliseconds;
  }

  LocalDate parse(String dateString) {
    return LocalDatePattern.iso
        .parse(dateString)
        .value;
  }

  int daysFromToday(LocalDate date) {
    return date
        .periodSince(today)
        .days;
  }

}
