import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/verse/verse.dart';
import 'package:remem_me/widgets/widgets.dart';

import '../localization.dart';

enum ExtraAction { toggleAllComplete, clearSelected }


class ExtraActions extends StatelessWidget {
  ExtraActions({Key key}) : super(key: RememMeKeys.extraActionsButton);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<VersesBloc, VersesState>(
      builder: (context, state) {
        if (state is VersesLoadSuccess) {
          bool allComplete =
          (BlocProvider.of<VersesBloc>(context).state as VersesLoadSuccess)
              .verses
              .every((verse) => verse.selected);
          return PopupMenuButton<ExtraAction>(
            key: RememMeKeys.extraActionsPopupMenuButton,
            onSelected: (action) {
              switch (action) {
                case ExtraAction.clearSelected:
                  BlocProvider.of<VersesBloc>(context).add(ClearCompleted());
                  break;
                case ExtraAction.toggleAllComplete:
                  BlocProvider.of<VersesBloc>(context).add(ToggleAll());
                  break;
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuItem<ExtraAction>>[
              PopupMenuItem<ExtraAction>(
                key: RememMeKeys.toggleAll,
                value: ExtraAction.toggleAllComplete,
                child: Text(
                  allComplete
                      ? RememMeLocalizations.of(context).markAllUnselected
                      : RememMeLocalizations.of(context).markAllSelected,
                ),
              ),
              PopupMenuItem<ExtraAction>(
                key: RememMeKeys.clearSelected,
                value: ExtraAction.clearSelected,
                child: Text(
                  RememMeLocalizations.of(context).clearSelected,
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