import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/widgets/widgets.dart';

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
        builder: (BuildContext ctx, FlashcardState state) {
      if(state is FlashcardFinished) Navigator.pop(ctx);
      return Theme(
          data: RememMeTheme.dark
              .copyWith(iconTheme: IconThemeData(color: Colors.white54)),
          child: state is FlashcardRun
              ? Scaffold(
                  appBar: AppBar(
                    title: Text(state.verse.reference),
                    // actions: _menu(ctx),
                    backgroundColor: Colors.transparent,
                  ),
                  body: FlashcardController(),
                  //floatingActionButton:
                  //   tab == ListTab.NEW ? _commitButton(ctx) : null,
                  floatingActionButtonLocation:
                      FloatingActionButtonLocation.endDocked,
                )
              : Text('Loading Flashcards...'));
    });
  }
/*FlashcardsScreen([this.bloc]);

  final VerseListBloc bloc;

  @override
  Widget build(BuildContext ctx) {
    final bloc = this.bloc ?? Provider.of<VerseListBloc>(ctx);
    return StreamBuilder(
      stream: bloc.currentVerse$,
      builder: (BuildContext ctx,
          AsyncSnapshot<Tuple4<Verse, int, ListTab, int>> snapshot) {
        return snapshot.hasData
            ? _FlashcardScreen(bloc,
                verse: snapshot.data.item1,
                position: snapshot.data.item2,
                tab: snapshot.data.item3,
                length: snapshot.data.item4)
            : Text('No Data');
      },
    );

    // return _FlashcardScreen();
  }
}

/// Scaffold to present a verse for review
/// Includes app bar with title and actions related to the verse
/// and the verse in flashcard form
class _FlashcardScreen extends StatelessWidget {
  _FlashcardScreen(this.bloc,
      {this.verse, this.position, this.tab, this.length});

  final VerseListBloc bloc;
  final Verse verse;
  final int position;
  final ListTab tab;
  final int length;

  @override
  Widget build(BuildContext ctx) {
    return Theme(
        data: RememMeTheme.dark
            .copyWith(iconTheme: IconThemeData(color: Colors.white54)),
        child: Scaffold(
          appBar: AppBar(
            title: Text(verse.reference),
            actions: _menu(ctx),
            backgroundColor: Colors.transparent,
          ),
          body: Flashcard(bloc,
              verse: verse, tab: tab, position: position, length: length),
          floatingActionButton: tab == ListTab.NEW ? _commitButton(ctx) : null,
          floatingActionButtonLocation: FloatingActionButtonLocation.endDocked,
        ));
  }

  /// Creates a menu for actions related to the verse
  List<Widget> _menu(BuildContext ctx) {
    return <Widget>[
      IconButton(
        icon: Icon(Icons.edit),
        onPressed: () => _do(ctx, FlashcardMenuAction.editVerse),
      ),
      PopupMenuButton<FlashcardMenuAction>(
        onSelected: (FlashcardMenuAction action) => _do(ctx, action),
        itemBuilder: (BuildContext context) =>
            <PopupMenuEntry<FlashcardMenuAction>>[
          PopupMenuItem<FlashcardMenuAction>(
            value: FlashcardMenuAction.moveToNew,
            child: Text(L10ns.of(ctx).translate('Verse_moveToNew')),
          ),
          PopupMenuItem<FlashcardMenuAction>(
            value: FlashcardMenuAction.moveToDue,
            child: Text(L10ns.of(ctx).translate('Verse_moveToDue')),
          ),
        ],
      )
    ];
  }

  /// Perfoms actions initiated from the menu
  _do(BuildContext ctx, FlashcardMenuAction action) async {
    switch (action) {
      case FlashcardMenuAction.editVerse:
        final id = await Navigator.push(
          ctx,
          CupertinoPageRoute(
              builder: (ctx) =>
                  VerseEditPage(verse: verse.toCompanion(false))),
        );
        print('Edited verse: $id');
        bloc.loadVerses();
        break;

      case FlashcardMenuAction.moveToNew:
        await bloc.moveToNew(verse);
        bloc.loadVerses();
        Navigator.pop(ctx);
        break;

      case FlashcardMenuAction.moveToDue:
        await bloc.moveToDue(verse);
        bloc.loadVerses();
        Navigator.pop(ctx);
        break;
    }
  }

  Widget _commitButton(BuildContext ctx) {
    return Padding(padding: EdgeInsets.only(bottom: 8.0, right: 16.0),
        child: FloatingActionButton(
      onPressed: () async {
        await bloc.commit(verse);
        Navigator.pop(ctx);
      },
      backgroundColor: Colors.blueGrey[100],
      child: Icon(
        Icons.school,
        color: Theme.of(ctx).primaryColor,
        size: 32.0,
      ),
    ));
  }*/
}
