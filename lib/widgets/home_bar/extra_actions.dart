import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/entities/entities.dart';
import 'package:remem_me/blocs/verses/verses.dart';
import 'package:remem_me/l10n.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/verse_service.dart';
import 'package:remem_me/widget_keys.dart';
import 'package:time_machine/time_machine.dart';
import 'package:verses_app_core/verses_app_core.dart';

class ExtraActions extends StatelessWidget {
  ExtraActions({Key key}) : super(key: ArchSampleKeys.extraActionsButton);

  @override
  Widget build(BuildContext ctx) {
    return BlocBuilder<SelectionBloc, Map<int, Verse>>(builder: (ctx, state) {
      final box = BlocProvider.of<TabBloc>(ctx).state;
      final menuItems = <PopupMenuItem<ExtraVerseAction>>[
        PopupMenuItem<ExtraVerseAction>(
          value: ExtraVerseAction.delete,
          child: Text(L10ns.of(ctx).t8('menu_delete')),
        ),
      ];
      if ([Box.DUE, Box.KNOWN].contains(box)) {
        menuItems.add(PopupMenuItem<ExtraVerseAction>(
          value: ExtraVerseAction.moveToNew,
          child: Text(L10ns.of(ctx).t8('menu_to_new')),
        ));
      }
      if ([Box.KNOWN].contains(box)) {
        menuItems.add(PopupMenuItem<ExtraVerseAction>(
          value: ExtraVerseAction.moveToDue,
          child: Text(L10ns.of(ctx).t8('menu_to_due')),
        ));
      }
      return PopupMenuButton<ExtraVerseAction>(
        key: RememMeKeys.extraActionsPopupMenuButton,
        itemBuilder: (BuildContext ctx) => menuItems,
        onSelected: (action) {
          switch (action) {
            case ExtraVerseAction.moveToNew:
              BlocProvider.of<VersesBloc>(ctx).add(EntitiesUpdated<Verse>(state
                  .values
                  .map((verse) => VerseService().movedToNew(verse))
                  .toList()));
              //Navigator.pop(ctx); see https://medium.com/@felangelov/hi-eliseu-codinhoto-zeucxb-glad-you-enjoyed-the-post-4e2ea186e39f
              break;
            case ExtraVerseAction.moveToDue:
              BlocProvider.of<VersesBloc>(ctx).add(EntitiesUpdated<Verse>(state
                  .values
                  .map((verse) => VerseService().movedToDue(verse))
                  .toList()));
              //Navigator.pop(ctx);
              break;
            case ExtraVerseAction.delete:
              BlocProvider.of<VersesBloc>(ctx).add(EntitiesUpdated<Verse>(
                  state.values.map((verse) => verse.copyWith(deleted: true)).toList()));
              break;
          }
          BlocProvider.of<SelectionBloc>(ctx).add(SelectionUpdated({}));
        },
      );
    }
        //return Container(key: RememMeKeys.extraActionsEmptyContainer);,
        );
  }
}
