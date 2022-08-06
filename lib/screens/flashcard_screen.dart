import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/current_account/current_account.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/verse_service.dart';
import 'package:remem_me/widgets/home_bar/undo_button.dart';
import 'package:remem_me/widgets/search/stacked_bar.dart';
import 'package:remem_me/widgets/widgets.dart';

// This is the type used by the popup menu.
enum FlashcardMenuAction { edit, study, share }

/// Navigation endpoint for flashcards
/// Listens for the current verse (which keeps changing during a reviewing process)
/// and creates a new flashcard screen for it
class FlashcardScreen extends StatelessWidget {
  final FlashcardBloc bloc;
  final void Function(Verse)? onEdit;
  final void Function(Verse) onStudy;
  final void Function(Verse) onShare;

  const FlashcardScreen(
      {Key? key, required this.bloc, this.onEdit, required this.onStudy, required this.onShare})
      : super(key: key);

  @override
  Widget build(BuildContext ctx) {
    return BlocBuilder<FlashcardBloc, FlashcardState>(
      bloc: bloc,
        builder: (BuildContext ctx, FlashcardState state) => Scaffold(
              appBar: StackedBar(
                  base: AppBar(
                    title: Text(_titleText(ctx, state)),
                    actions: state is FlashcardRun ? _menu(ctx, state) : null,
                  ),
                  overlay: state is MultiFlashcardRun
                      ? _progressIndicator(state, ctx)
                      : const SizedBox.shrink()),
              body: FlashcardController(bloc: bloc),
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
                color: Theme.of(ctx).colorScheme.secondaryContainer,
                height: 4)),
        Expanded(
            flex: state.verses.length,
            child: Container(color: Colors.transparent, height: 4)),
        Expanded(
            flex: state.countRemembered,
            child: Container(
                color: Theme.of(ctx).colorScheme.primaryContainer, height: 4)),
      ]),
    );
  }

  _titleText(BuildContext ctx, FlashcardState state) {
    if (state is FlashcardRun) {
      if (state.reverse &&
              (!inject.get<CurrentAccount>().referenceIncluded ||
                  [VerseService().lines(state.verse).length, 0]
                      .contains(state.revealLines)) ||
          state.box == Box.KNOWN && state is SingleFlashcardRun) {
        return state.verse.topic != null && state.verse.topic!.isNotEmpty
            ? VerseService().title(state.verse)
            : state.verse.reference;
      } else {
        if (state.inverse) {
          return '${(L10n.of(ctx).locale.languageCode == 'es') ? '¿' : ''}'
              '${L10n.of(ctx).t8('Verse.reference')}?';
        } else {
          return '${(L10n.of(ctx).locale.languageCode == 'es') ? '¿' : ''}'
              '${L10n.of(ctx).t8('Verse.passage')}?';
        }
      }
    } else {
      return '';
    }
  }

  /// Creates a menu for actions related to the verse
  List<Widget> _menu(BuildContext ctx, FlashcardRun run) {
    return <Widget>[
      if (run is MultiFlashcardRun && run.before != null)
        UndoButton(
          onUndo: () => bloc.add(FlashcardAction(VerseAction.UNDONE)),
        ),
      IconButton(
        tooltip: L10n.of(ctx).t8('Study.title'),
        icon: const Icon(Icons.school_rounded),
        onPressed: () => _do(ctx, run, FlashcardMenuAction.study),
      ),
      PopupMenuButton<FlashcardMenuAction>(
        icon: const Icon(Icons.more_vert_rounded),
        onSelected: (FlashcardMenuAction action) => _do(ctx, run, action),
        itemBuilder: (BuildContext context) =>
            <PopupMenuEntry<FlashcardMenuAction>>[
          if (onEdit != null)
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
  void _do(
      BuildContext ctx, FlashcardRun run, FlashcardMenuAction action) async {
    switch (action) {
      case FlashcardMenuAction.edit:
        return onEdit!(run.verse);
      case FlashcardMenuAction.study:
        return onStudy(run.verse);
      case FlashcardMenuAction.share:
        return onShare(run.verse);
    }
  }
}
