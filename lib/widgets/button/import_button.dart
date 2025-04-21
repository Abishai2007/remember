import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/models/collections/collections.dart';
import 'package:repository/repository.dart';

import '../../blocs/blocs.dart';
import '../../theme.dart';

class ImportButton extends StatelessWidget {
  final Publisher publisher;
  final bool isEnabled;
  final void Function(BuildContext) onImport;

  const ImportButton(
      {super.key,
      required this.publisher,
      this.isEnabled = true,
      required this.onImport});

  @override
  Widget build(BuildContext context) {
    final hasCurrentAccount = I<CurrentAccount>().id > -1;
    final auth = I<AuthBloc>().state;

    return IconButton(
        disabledColor: AppTheme.dark.disabledColor,
        tooltip: L10n.of(context).t8('Verses.import') +
            (auth is Access
                ? hasCurrentAccount
                    ? ''
                    : ' (${L10n.of(context).t8('Account.missing')})'
                : ' (${L10n.of(context).t8('User.login.required')})'),
        icon: const Icon(Icons.download_rounded),
        onPressed: auth is Access &&
                hasCurrentAccount &&
                I<CurrentAccount>().id != publisher.id &&
                isEnabled
            ? () => onImport(context)
            : null);
  }
}
