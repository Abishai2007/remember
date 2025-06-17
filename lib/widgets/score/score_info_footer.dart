import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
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

    final dateStr = showDate
        ? ' • ${DateFormat('yyyy-MM-dd').format(customDate ?? DateTime.now())}'
        : '';

    final additionalStr = additionalText != null && additionalText!.isNotEmpty
        ? ' • $additionalText'
        : '';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Flexible(
            child: Text(
              '${currentAccount.name}$dateStr$additionalStr',
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurface.withOpacity(0.6),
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
