import 'package:intl/intl.dart';
import 'package:app_core/app_core.dart';
import 'package:time_machine/time_machine.dart';

/// Compares a LocalDate to today in days
class FromToday {
  FromToday(this.l10n);

  final L10n l10n;

  String? format(LocalDate? date) {
    if (date == null) {
      return '';
    }
    final days = DateService().daysFromToday(date);
    if (days > 1) {
      return l10n.t8('Days.after', [days.toString()]);
    } else if (days == 1) {
      return l10n.t8('Days.tomorrow');
    } else if (days == 0) {
      return l10n.t8('Days.today');
    } else if (days == -1) {
      return l10n.t8('Days.yesterday');
    } else {
      return l10n.t8('Days.before', [(-days).toString()]);
    }
  }

  String format2Lines(LocalDate date) {
    return date.toString('dddd', l10n.culture) +
        '\n' +
        DateFormat.yMMMMd(l10n.locale.toString()).format(date.toDateTimeUnspecified());
  }
}
