import 'package:intl/intl.dart';
import 'package:message_core/message_core.dart';

/// Compares a DateTime to today in days
class FromToday {
  FromToday(this.l10n);

  final L10n l10n;

  String? format(DateTime? date) {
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

  String format2Lines(DateTime date) {
    var locale = l10n.locale.languageCode;
    if (l10n.locale.countryCode != null) {
      locale += '_' + l10n.locale.countryCode!;
    }
    return DateFormat.EEEE(locale).format(date) +
        '\n' +
        DateFormat.yMMMMd(locale).format(date);
  }
}
