import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/routers/app_route_path.dart';
import 'package:remem_me/widgets/search/stacked_bar.dart';
import 'package:remem_me/widgets/widgets.dart';

// This is the type used by the popup menu.
enum FlashcardMenuAction { edit, study, share }

/// Navigation endpoint for flashcards
/// Listens for the current verse (which keeps changing during a reviewing process)
/// and creates a new flashcard screen for it
class FlashcardScreen extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return BlocBuilder<FlashcardBloc, FlashcardState>(
        builder: (BuildContext ctx, FlashcardState state) => Scaffold(
              appBar: StackedBar(
                  base: AppBar(
                    title: Text(_titleText(ctx, state)),
                    actions: state is FlashcardRun ? _menu(ctx, state) : null,
                  ),
                  overlay: state is MultiFlashcardRun
                      ? _progressIndicator(state, ctx)
                      : SizedBox.shrink()),
              body: FlashcardController(),
            ));
  }

  Positioned _progressIndicator(MultiFlashcardRun state, BuildContext ctx) {
    return Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Row(children: [
                          Expanded(
                              flex: state.countForgotten,
                              child: Container(
                                  color: Theme.of(ctx)
                                      .colorScheme
                                      .secondaryVariant,
                                  height: 4)),
                          Expanded(
                              flex: _countEmpty(state),
                              child: Container(
                                  color: Colors.transparent, height: 4)),
                          Expanded(
                              flex: state.countRemembered,
                              child: Container(
                                  color: Theme.of(ctx)
                                      .colorScheme
                                      .primaryVariant,
                                  height: 4)),
                        ]),
                      );
  }

  _countEmpty(MultiFlashcardRun state) {
    return state.inverse ? state.verses.length : state.verses.length -
        state.countRemembered -
        state.countForgotten;
  }

  _titleText(BuildContext ctx, FlashcardState state) {
    if (state is FlashcardRun) {
      if (state.reverse ||
          state.box == Box.KNOWN && state is SingleFlashcardRun) {
        return state.verse.reference;
      } else {
        if (state.inverse) {
          return (L10n.of(ctx)!.locale.languageCode == 'es')
              ? '¿'
              : '' + L10n.of(ctx)!.t8('Verse.reference')! + '?';
        } else {
          return (L10n.of(ctx)!.locale.languageCode == 'es')
              ? '¿'
              : '' + L10n.of(ctx)!.t8('Verse.passage')! + '?';
        }
      }
    } else {
      return '';
    }
  }

  /// Creates a menu for actions related to the verse
  List<Widget> _menu(BuildContext ctx, FlashcardRun run) {
    return <Widget>[
      IconButton(
        tooltip: L10n.of(ctx)!.t8('Button.edit'),
        icon: Icon(Icons.edit_rounded),
        onPressed: () => _do(ctx, run, FlashcardMenuAction.edit),
      ),
      IconButton(
        tooltip: L10n.of(ctx)!.t8('Study.title'),
        icon: Icon(Icons.school_rounded),
        onPressed: () => _do(ctx, run, FlashcardMenuAction.study),
      ),
      /*PopupMenuButton<FlashcardMenuAction>(
        onSelected: (FlashcardMenuAction action) => _do(ctx, state, action),
        itemBuilder: (BuildContext context) =>
            <PopupMenuEntry<FlashcardMenuAction>>[
          PopupMenuItem<FlashcardMenuAction>(
            value: FlashcardMenuAction.share,
            child: Text(L10n.of(ctx)!.t8('Verse.share.title')!),
          ),
        ],
      )*/
    ];
  }

  /// Perfoms actions initiated from the menu
  _do(BuildContext ctx, FlashcardRun run, FlashcardMenuAction action) async {
    final nav = BlocProvider.of<NavigationCubit>(ctx);
    switch (action) {
      case FlashcardMenuAction.edit:
        nav.go(HomePath(id: run.verse.id, activity: 'edit'));
        /*Navigator.push<Verse>(
          ctx,
          MaterialPageRoute(builder: (context) => EditVerseScreen(onSave: (verse) async {
            await RepositoryProvider.of<VersesRepository>(ctx).update(verse);
            BlocProvider.of<VersesBloc>(ctx)
                .add(EntitiesUpdated<Verse>([verse], persist: false));
            BlocProvider.of<FlashcardBloc>(ctx).add(FlashcardVerseUpdated(verse));
          })),
        );*/
        //beamer.beamToNamed(AppLocation.verseEdit,
        //    data: run.verse);

        break;

      case FlashcardMenuAction.study:
        BlocProvider.of<StudyBloc>(ctx).add(StudyStarted(run.verse));
        nav.go(HomePath(id: run.verse.id, activity: 'study'));
        break;

      case FlashcardMenuAction.share:
        //Navigator.pop(ctx);
        break;
    }
  }
}
