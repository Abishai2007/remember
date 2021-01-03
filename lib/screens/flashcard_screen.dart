import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/widgets/widgets.dart';

import '../l10n.dart';
import '../routes.dart';
import '../theme.dart';
/*import 'package:provider/provider.dart';
import 'package:remem_me/bloc/verse_list_bloc.dart';
import 'package:remem_me/database/database.dart';
import 'package:remem_me/l10n.dart';
import 'package:remem_me/util/theme.dart';
import 'package:tuple/tuple.dart';

import '../verse_edit_page.dart';
import 'flashcard_controller.dart';*/

// This is the type used by the popup menu.
enum FlashcardMenuAction { editVerse, moveToDue, moveToNew }

/// Navigation endpoint for flashcards
/// Listens for the current verse (which keeps changing during a reviewing process)
/// and creates a new flashcard screen for it
class FlashcardScreen extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return BlocBuilder<FlashcardBloc, FlashcardState>(
        builder: (BuildContext ctx, FlashcardState state) => Theme(
            data: RememMeTheme.dark
                .copyWith(iconTheme: IconThemeData(color: Colors.white54)),
            child: Scaffold(
              appBar: AppBar(
                title: Text(_titleText(state)),
                actions: _menu(ctx, state),
                backgroundColor: Colors.transparent,
              ),
              body: FlashcardController(),
              //floatingActionButton:
              //   tab == ListTab.NEW ? _commitButton(ctx) : null,
              floatingActionButtonLocation:
                  FloatingActionButtonLocation.endDocked,
            )));
  }

  _titleText(FlashcardState state) {
    return state is FlashcardRun ? state.verse.reference : '';
  }

  /// Creates a menu for actions related to the verse
  List<Widget> _menu(BuildContext ctx, FlashcardState state) {
    return <Widget>[
      IconButton(
        icon: Icon(Icons.edit),
        onPressed: () => _do(ctx, state, FlashcardMenuAction.editVerse),
      ),
      PopupMenuButton<FlashcardMenuAction>(
        onSelected: (FlashcardMenuAction action) => _do(ctx, state, action),
        itemBuilder: (BuildContext context) =>
            <PopupMenuEntry<FlashcardMenuAction>>[
          PopupMenuItem<FlashcardMenuAction>(
            value: FlashcardMenuAction.moveToNew,
            child: Text(L10ns.of(ctx).t8('menu_to_new')),
          ),
          PopupMenuItem<FlashcardMenuAction>(
            value: FlashcardMenuAction.moveToDue,
            child: Text(L10ns.of(ctx).t8('menu_to_due')),
          ),
        ],
      )
    ];
  }

  /// Perfoms actions initiated from the menu
  _do(BuildContext ctx, FlashcardState state,
      FlashcardMenuAction action) async {
    switch (action) {
      case FlashcardMenuAction.editVerse:
        Verse verse = await Navigator.pushNamed(ctx, RememMeRoutes.editVerse,
            arguments: (state as FlashcardRun).verse);
        if (verse != null) {
          BlocProvider.of<FlashcardBloc>(ctx).add(FlashcardVerseUpdated(verse));
        }
        break;

      case FlashcardMenuAction.moveToNew:
        BlocProvider.of<FlashcardBloc>(ctx)
            .add(FlashcardAction(VerseAction.MOVED_TO_NEW));
        //Navigator.pop(ctx); see https://medium.com/@felangelov/hi-eliseu-codinhoto-zeucxb-glad-you-enjoyed-the-post-4e2ea186e39f
        break;

      case FlashcardMenuAction.moveToDue:
        BlocProvider.of<FlashcardBloc>(ctx)
            .add(FlashcardAction(VerseAction.MOVED_TO_DUE));
        //Navigator.pop(ctx);
        break;
    }
  }
}
