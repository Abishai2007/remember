import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/verses/verses.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/remem_me_keys.dart';
import 'package:verses_app_core/verses_app_core.dart';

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
                  .every((verse) => verse.due);
          return PopupMenuButton<ExtraAction>(
            key: FlutterVersesKeys.extraActionsPopupMenuButton,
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
                      ? ArchSampleLocalizations.of(context).markAllUndue
                      : ArchSampleLocalizations.of(context).markAllDue,
                ),
              ),
              PopupMenuItem<ExtraAction>(
                key: ArchSampleKeys.clearDue,
                value: ExtraAction.clearDue,
                child: Text(
                  ArchSampleLocalizations.of(context).clearDue,
                ),
              ),
            ],
          );
        }
        return Container(key: FlutterVersesKeys.extraActionsEmptyContainer);
      },
    );
  }
}
