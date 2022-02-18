import 'package:message_core/message_core.dart';
import 'package:time_machine/time_machine.dart';

/// Compares a DateTime to today in days
class FromToday {
  FromToday(this.l10ns);

  final L10n? l10ns;

  String? format(LocalDate? date) {
    if(date == null) {
      return '';
    }
    final days = DateService().daysFromToday(date);
    if(days > 1) {
      return l10ns!.t8('Days.after', [days.toString()]);
    } else if(days == 1) {
      return l10ns!.t8('Days.tomorrow');
    } else if (days == 0) {
      return l10ns!.t8('Days.today');
    } else if (days == -1) {
      return l10ns!.t8('Days.yesterday');
    } else {
      return l10ns!.t8('Days.before', [(-days).toString()]);
    }
  }

}