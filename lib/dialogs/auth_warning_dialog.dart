import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/services/file_export_service.dart';
import 'package:repository/repository.dart';

/// Dialog shown when authentication is suspended due to persistent auth failures.
///
/// Gives the user options to:
/// - Export their data before potentially losing access
/// - Log out immediately
/// - Continue using the app offline (dismiss dialog)
class AuthWarningDialog {
  final String message;

  const AuthWarningDialog({required this.message});

  Future<void> show(BuildContext ctx) {
    return showDialog(
      context: ctx,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(L10n.of(ctx).t8('Dialog.authWarning.title')),
        content: SingleChildScrollView(
          child: ListBody(
            children: <Widget>[
              Text(message),
              const SizedBox(height: 16),
              Text(
                L10n.of(ctx).t8('Dialog.authWarning.summary'),
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        actionsAlignment: MainAxisAlignment.spaceBetween,
        actions: <Widget>[
          // Continue Offline (dismiss)
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(ctx).textTheme.bodySmall!.color,
            ),
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              L10n.of(ctx).t8('Dialog.authWarning.continueOffline').toUpperCase(),
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Export Data
              TextButton(
                onPressed: () async {
                  await _exportData(ctx);
                  if (ctx.mounted) Navigator.of(ctx).pop();
                },
                child: Text(
                  L10n.of(ctx).t8('File.export').toUpperCase(),
                ),
              ),
              const SizedBox(width: 8),
              // Log Out
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(ctx).colorScheme.error,
                ),
                onPressed: () {
                  Navigator.of(ctx).pop();
                  I<ReplicationBloc>().add(const RplLoggedOut());
                },
                child: Text(
                  L10n.of(ctx).t8('Auth.logout').toUpperCase(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _exportData(BuildContext ctx) async {
    final tabState = I<TabBloc>().state;
    final bloc = OrderedVersesBloc.from(tabState);
    if (bloc.state is OrderSuccess) {
      final verses = (bloc.state as OrderSuccess).verses;
      final isExported = await FileExportService().writeCsv(verses);
      I<MessageService>().info(
        L10n.current.t8('File.export.success', [(isExported ? verses.length : 0).toString()]),
      );
    }
  }
}
