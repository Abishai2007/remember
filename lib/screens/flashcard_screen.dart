import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/routers/app_route_path.dart';
import 'package:remem_me/services/account_service.dart';
import 'package:remem_me/services/verse_service.dart';
import 'package:remem_me/utils/const.dart';
import 'package:remem_me/widgets/search/stacked_bar.dart';
import 'package:remem_me/widgets/widgets.dart';
import 'package:share_plus/share_plus.dart';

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
                color: Theme.of(ctx).colorScheme.secondaryVariant, height: 4)),
        Expanded(
            flex: state.verses.length,
            child: Container(color: Colors.transparent, height: 4)),
        Expanded(
            flex: state.countRemembered,
            child: Container(
                color: Theme.of(ctx).colorScheme.primaryVariant, height: 4)),
      ]),
    );
  }

  _titleText(BuildContext ctx, FlashcardState state) {
    if (state is FlashcardRun) {
      if (state.reverse &&
              (!AccountService().current.referenceIncluded ||
                  [VerseService().lines(state.verse).length, 0]
                      .contains(state.revealLines)) ||
          state.box == Box.KNOWN && state is SingleFlashcardRun) {
        return state.verse.reference;
      } else {
        if (state.inverse) {
          return ((L10n.of(ctx).locale.languageCode == 'es') ? '¿' : '') +
              L10n.of(ctx).t8('Verse.reference') +
              '?';
        } else {
          return ((L10n.of(ctx).locale.languageCode == 'es') ? '¿' : '') +
              L10n.of(ctx).t8('Verse.passage') +
              '?';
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
        tooltip: L10n.of(ctx).t8('Study.title'),
        icon: Icon(Icons.school_rounded),
        onPressed: () => _do(ctx, run, FlashcardMenuAction.study),
      ),
      PopupMenuButton<FlashcardMenuAction>(
        onSelected: (FlashcardMenuAction action) => _do(ctx, run, action),
        itemBuilder: (BuildContext context) =>
            <PopupMenuEntry<FlashcardMenuAction>>[
          PopupMenuItem<FlashcardMenuAction>(
            value: FlashcardMenuAction.edit,
            child: Text(L10n.of(ctx).t8('Button.edit')),
          ),
          PopupMenuItem<FlashcardMenuAction>(
            value: FlashcardMenuAction.share,
            child: Text(L10n.of(ctx).t8('Verse.share.title')),
          ),
        ],
      )
    ];
  }

  /// Perfoms actions initiated from the menu
  _do(BuildContext ctx, FlashcardRun run, FlashcardMenuAction action) async {
    final nav = BlocProvider.of<NavigationCubit>(ctx);
    switch (action) {
      case FlashcardMenuAction.edit:
        nav.go(HomePath(id: run.verse.id, activity: 'edit'));
        break;

      case FlashcardMenuAction.study:
        BlocProvider.of<StudyBloc>(ctx).add(StudyStarted(run.verse));
        nav.go(HomePath(id: run.verse.id, activity: 'study'));
        break;

      case FlashcardMenuAction.share:
        var subject = run.verse.reference;
        if (run.verse.topic != null) {
          subject = '${run.verse.topic} (${run.verse.reference})';
        }
        Share.share('${run.verse.passage}\n\n$subject\n$WEB_URL',
            subject: subject);
        break;
    }
  }
}
