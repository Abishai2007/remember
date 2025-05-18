import 'package:app_core/app_core.dart';

class Streak {
  final LocalDate endDate;
  final int value;

  Streak(this.endDate, this.value);

  @override
  String toString() {
    return '${endDate.formatIso()}:$value';
  }

  static Streak parse(String string) {
    final parts = string.split(':');
    if (parts.length != 2) {
      throw FormatException('Invalid streak format: $string');
    }
    final date = LocalDate.parse(parts[0]);
    final value = int.parse(parts[1]);
    return Streak(date, value);
  }

}