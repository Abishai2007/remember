import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/bloc/bloc_provider.dart';
import 'package:remem_me/bloc/overview_bloc.dart';
import 'package:remem_me/model/verse.dart';
import 'package:tuple/tuple.dart';

import 'flashcard.dart';
import 'scaled_text.dart';
import 'verse_edit_page.dart';

// This is the type used by the popup menu.
enum FlashcardMenuAction { editVerse, moveToDue, moveToNew }

class FlashcardPage extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return StreamBuilder(
      stream: BlocProvider.of<OverviewBloc>(ctx).currentVerse$,
      builder: (BuildContext ctx,
          AsyncSnapshot<Tuple3<Verse, int, ListTab>> snapshot) {
        return snapshot.hasData
            ? _FlashcardScreen(
                verse: snapshot.data.item1,
                position: snapshot.data.item2,
                tab: snapshot.data.item3)
            : ScaledText('No Data');
      },
    );

    // return _FlashcardScreen();
  }
}

class _FlashcardScreen extends StatelessWidget {
  _FlashcardScreen({this.verse, this.position, this.tab});

  final Verse verse;
  final int position;
  final ListTab tab;

  @override
  Widget build(BuildContext ctx) {
    return Scaffold(
        appBar: AppBar(
          title: Text(verse.reference),
          backgroundColor: Colors.transparent,
          actions: _menu(ctx),
        ),
        body: Container(
            margin: EdgeInsets.all(16.0), child: _dismissibleCard(ctx)));
  }

  _dismissibleCard(ctx) {
    switch (tab) {
      case ListTab.NEW:
        return _cardNew(ctx);
      case ListTab.DUE:
        return _cardDue(ctx);
      default:
        return Text('Not implemented');
    }
  }

  _cardNew(BuildContext ctx) {
    final bloc = BlocProvider.of<OverviewBloc>(ctx);

    return StreamBuilder(
        stream: bloc.isFrontVisible$,
        builder: (BuildContext context, AsyncSnapshot<bool> snapshot) {
          return snapshot.hasData && snapshot.data
              ? Container(
                  constraints: BoxConstraints.expand(),
                  child: Flashcard(verse: verse))
              : Dismissible(
                  key: Key(verse.reference),
                  background: _backgroundCommit(ctx),
                  secondaryBackground: null,
                  onDismissed: (direction) {
                    if (direction == DismissDirection.startToEnd) {
                      bloc.commit(verse);
                    }
                    Navigator.pop(ctx);
                  },
                  child: Container(
                      constraints: BoxConstraints.expand(),
                      child: Flashcard(verse: verse)));
        });
  }

  _cardDue(BuildContext ctx) {
    final bloc = BlocProvider.of<OverviewBloc>(ctx);
    return Dismissible(
        key: Key(verse.reference),
        background: _backgroundRemember(ctx),
        secondaryBackground: _backgroundRelearn(ctx),
        onDismissed: (direction) {
          if (direction == DismissDirection.startToEnd) {
            bloc.remember(verse);
          } else {
            bloc.relearn(verse);
          }
          Navigator.pop(ctx);
        },
        child: Container(
            constraints: BoxConstraints.expand(),
            child: Flashcard(verse: verse)));
  }

  Widget _backgroundCommit(BuildContext ctx) {
    return Container(
        alignment: Alignment.centerLeft,
        child: Icon(Icons.input, size: 64.0, color: Theme.of(ctx).hintColor));
  }

  Container _backgroundRemember(BuildContext ctx) {
    return Container(
        alignment: Alignment.centerLeft,
        child: Icon(Icons.done, size: 64.0, color: Theme.of(ctx).accentColor));
  }

  Container _backgroundRelearn(BuildContext ctx) {
    return Container(
        alignment: Alignment.centerRight,
        child: Icon(
          Icons.clear,
          size: 64.0,
          color: Theme.of(ctx).primaryColor,
        ));
  }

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
          const PopupMenuItem<FlashcardMenuAction>(
            value: FlashcardMenuAction.moveToNew,
            child: ScaledText('Move to New'), // todo: i18n
          ),
          const PopupMenuItem<FlashcardMenuAction>(
            value: FlashcardMenuAction.moveToDue,
            child: ScaledText('Move to Due'), // todo: i18n
          ),
        ],
      )
    ];
  }

  _do(BuildContext ctx, FlashcardMenuAction action) async {
    OverviewBloc bloc = BlocProvider.of<OverviewBloc>(ctx);
    switch (action) {
      case FlashcardMenuAction.editVerse:
        final id = await Navigator.push(
          ctx,
          CupertinoPageRoute(builder: (ctx) => VerseEditPage(verse: verse)),
        );
        print('Edited verse: $id');
        bloc.fetchVerses();
        break;

      case FlashcardMenuAction.moveToNew:
        await bloc.moveToNew(verse);
        bloc.fetchVerses();
        break;

      case FlashcardMenuAction.moveToDue:
        await bloc.moveToDue(verse);
        bloc.fetchVerses();
        break;
    }
  }
}
