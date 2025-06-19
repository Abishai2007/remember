import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/blocs/blocs.dart';

/// A subtle footer widget to display account name and date information
/// for sharing score charts with accountability partners
class ScoreInfoFooter extends StatelessWidget {
  /// Whether to show the date (some views already include date information)
  final bool showDate;

  /// Custom date to display (defaults to current date)
  final DateTime? customDate;

  /// Additional text to display
  final String? additionalText;

  /// Constructor
  const ScoreInfoFooter({
    super.key,
    this.showDate = true,
    this.customDate,
    this.additionalText,
  });

  @override
  Widget build(BuildContext context) {
    final currentAccount = I<CurrentAccount>().state;
    if (currentAccount == null) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final locale = L10n.of(context).locale;

    // Get current date as DateTime, then convert to LocalDate
    final dateTime = customDate ?? DateTime.now();
    final localDate = LocalDate(dateTime.year, dateTime.month, dateTime.day);

    // Always show the date in localized format
    final dateStr = ' • ${localDate.formatDate(locale)}';

    final additionalStr = additionalText != null && additionalText!.isNotEmpty
        ? ' • $additionalText'
        : '';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Flexible(
            child: Text(
              '${currentAccount.name}$dateStr$additionalStr',
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.6),
                fontStyle: FontStyle.italic,
              ),
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}
