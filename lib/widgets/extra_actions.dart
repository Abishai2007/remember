import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/verses/verses.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/verse_service.dart';
import 'package:remem_me/widget_keys.dart';
import 'package:time_machine/time_machine.dart';
import 'package:verses_app_core/verses_app_core.dart';

import '../l10n.dart';

class ExtraActions extends StatelessWidget {
  ExtraActions({Key key}) : super(key: ArchSampleKeys.extraActionsButton);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<VersesBloc, VersesState>(
      builder: (context, state) {
        if (state is VersesLoadSuccess) {
          bool alldue =
              (BlocProvider.of<VersesBloc>(context).state as VersesLoadSuccess)
                  .verses
                  .every((verse) {
                    final due = VerseService().due(verse);
                    return due != null && due <= LocalDate.today();
                  });
          return PopupMenuButton<ExtraAction>(
            key: RememMeKeys.extraActionsPopupMenuButton,
            onSelected: (action) {
              switch (action) {
                case ExtraAction.clearDue:
                  BlocProvider.of<VersesBloc>(context).add(ClearDue());
                  break;
                case ExtraAction.toggleAllDue:
                  BlocProvider.of<VersesBloc>(context).add(ToggleAll());
                  break;
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuItem<ExtraAction>>[
              PopupMenuItem<ExtraAction>(
                key: ArchSampleKeys.toggleAll,
                value: ExtraAction.toggleAllDue,
                child: Text(
                  alldue
                      ? L10ns.of(context).t8('reviewed_verses')
                      : L10ns.of(context).t8('due_verses'),
                ),
              ),
              PopupMenuItem<ExtraAction>(
                key: ArchSampleKeys.clearDue,
                value: ExtraAction.clearDue,
                child: Text(
                  L10ns.of(context).t8('menu_delete'),
                ),
              ),
            ],
          );
        }
        return Container(key: RememMeKeys.extraActionsEmptyContainer);
      },
    );
  }
}
