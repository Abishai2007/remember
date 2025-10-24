import 'package:app_core/app_core.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/verse_service.dart';
import 'package:remem_me/widgets/widgets.dart';
import 'package:repository/repository.dart';
import 'package:url_launcher/url_launcher.dart';

import '../dialogs/dialogs.dart';
import '../models/collections/collections.dart';
import '../services/bible_service.dart';
import '../util/util.dart';

// This is the type used by the popup menu.
enum FlashcardMenuAction { edit, study, share, shareStop, tags, bible, help }

/// Extension to provide menu item information
extension FlashcardMenuInfo on FlashcardMenuAction {
  IconData get icon {
    switch (this) {
      case FlashcardMenuAction.edit:
        return Icons.edit_rounded;
      case FlashcardMenuAction.study:
        return Icons.school_rounded;
      case FlashcardMenuAction.share:
        return SystemUtil.isAppleSystem()
            ? CupertinoIcons.share
            : Icons.share_rounded;
      case FlashcardMenuAction.shareStop:
        return Icons.block;
      case FlashcardMenuAction.tags:
        return Icons.label_rounded;
      case FlashcardMenuAction.bible:
        return Icons.menu_book_rounded;
      case FlashcardMenuAction.help:
        return Icons.help_outline_rounded;
    }
  }

  String getTooltip(BuildContext context) {
    switch (this) {
      case FlashcardMenuAction.edit:
        return L10n.of(context).t8('Tooltip.edit');
      case FlashcardMenuAction.study:
        return L10n.of(context).t8('Tooltip.study');
      case FlashcardMenuAction.share:
        return L10n.of(context).t8('Tooltip.share');
      case FlashcardMenuAction.shareStop:
        return L10n.of(context).t8('Tooltip.shareStop');
      case FlashcardMenuAction.tags:
        return L10n.of(context).t8('Tooltip.tags');
      case FlashcardMenuAction.bible:
        return L10n.of(context).t8('Tooltip.bible');
      case FlashcardMenuAction.help:
        return L10n.of(context).t8('Tooltip.help');
    }
  }
}

/// Navigation endpoint for flashcards
/// Listens for the current verse (which keeps changing during a reviewing process)
/// and creates a new flashcard screen for it
class FlashcardScreen extends StatelessWidget {
  final void Function(Verse)? onEdit;
  final void Function(Verse) onStudy;
  final void Function(Verse) onShare;
  final void Function(Verse)? onShareStop;

  const FlashcardScreen(
      {super.key,
      this.onEdit,
      required this.onStudy,
      required this.onShare,
      this.onShareStop});

  @override
  Widget build(BuildContext context) {
    return BlocListener<FlashcardBloc, FlashcardState>(
      listener: (ctx, state) {
        // Handle navigation side effects
        if (state is FlashcardEnd) {
          Navigator.pop(ctx);
        }
      },
      child: BlocBuilder<FlashcardBloc, FlashcardState>(
        buildWhen: (previous, current) {
          // Rebuild for state type changes
          if (previous.runtimeType != current.runtimeType) return true;
          if (previous is! FlashcardRun || current is! FlashcardRun) return true;

          // Rebuild when AppBar or ProgressBar dependencies change
          return previous.verse.id != current.verse.id ||
                 previous.index != current.index ||
                 previous.reverse != current.reverse ||
                 previous.visible != current.visible ||
                 previous.revealLines != current.revealLines ||
                 previous.countRemembered != current.countRemembered ||
                 previous.countForgotten != current.countForgotten ||
                 previous.previous != current.previous ||
                 previous.box != current.box ||
                 previous.inverse != current.inverse ||
                 previous.quizzing != current.quizzing ||
                 previous.verses.length != current.verses.length ||
                 previous.discrete != current.discrete;
          // Note: explicitly NOT checking hinting or flipping fields
        },
        builder: (BuildContext ctx, FlashcardState state) => Scaffold(
          appBar: StackedBar(
            base: AppBar(
              titleSpacing: state is FlashcardRun &&
                      state.verse is ShareVerse &&
                      screenSize(ctx) != ScreenSize.small
                  ? 16.0
                  : 0.0,
              title: Text(_titleText(ctx, state)),
              actions: state is FlashcardRun ? _menu(ctx, state) : null,
            ),
            overlay: state is FlashcardRun
                ? ProgressBar(
                    countWrong: state.countForgotten,
                    countToGo: state.verses.length,
                    countRight: state.countRemembered)
                : const SizedBox.shrink(),
          ),
          drawer: state is FlashcardRun &&
                  state.verse is ShareVerse &&
                  screenSize(ctx) == ScreenSize.small
              ? NavDrawer()
              : null,
          body: FlashcardController(
            bloc: BlocProvider.of<FlashcardBloc>(ctx),
            state: state,
          ),
        ),
      ),
    );
  }

  String _titleText(BuildContext ctx, FlashcardState state) {
    if (state is FlashcardRun) {
      if ((!state.quizzing ||
              state.reverse) &&
          (!I<CurrentAccount>().referenceIncluded ||
              [VerseService().lines(state.verse).length, 0]
                  .contains(state.revealLines))) {
        return state.verse.topic != null && state.verse.topic!.isNotEmpty
            ? VerseService().title(state.verse)
            : state.verse.reference;
      } else {
        return L10n.of(ctx).t8(state.inverse
            ? 'Flashcard.sayReference'
            : state.box == VerseBox.NEW
                ? 'Flashcard.learnPassage'
                : 'Flashcard.sayPassage');
      }
    } else {
      return '';
    }
  }

  /// Creates a menu for actions related to the verse
  List<Widget> _menu(BuildContext ctx, FlashcardRun run) {
    var verses = run.verses;
    var index = run.index;
    if (BlocProvider.of<FlashcardBloc>(ctx) is CollectionFlashcardBloc) {
      verses = [verses[index]];
      index = 0;
    }
    return <Widget>[
      if (BlocProvider.of<FlashcardBloc>(ctx) is HomeFlashcardBloc &&
          !run.reverse &&
          run.previous != null)
        _undoButton(ctx),
      if (run.reverse) TtsButton(verses: verses, index: index, box: run.box),
      if (run.verse is ShareVerse) _importButton(ctx, run),
      if (run.verse is! ShareVerse && !run.reverse && run.previous == null)
        const HelpButton('study/'),
      _popupMenuButton(ctx, run)
    ];
  }

  UndoButton _undoButton(BuildContext ctx) {
    return UndoButton(
      onUndo: () => BlocProvider.of<FlashcardBloc>(ctx)
          .add(const FlashcardAction(VerseAction.UNDONE)),
    );
  }

  ImportButton _importButton(BuildContext ctx, FlashcardRun run) {
    return ImportButton(
      isEnabled: true,
      publisher: (run.verse as ShareVerse).publisher,
      onImport: (ctx) {
        BlocProvider.of<FlashcardBloc>(ctx).add(FlashcardImported());
      },
    );
  }

  Widget _popupMenuButton(BuildContext ctx, FlashcardRun run) {
    return FutureBuilder(
        future: I<BibleService>().init(I<CurrentAccount>().language),
        builder: (context, snapshot) {
          // Create list of available menu items based on conditions
          final List<FlashcardMenuAction> availableActions = [
            FlashcardMenuAction.study,
            if (onEdit != null) FlashcardMenuAction.edit,
            if (onEdit != null) FlashcardMenuAction.tags,
            FlashcardMenuAction.share,
            if (onShareStop != null && run.verse.shared != null)
              FlashcardMenuAction.shareStop,
            if (snapshot.connectionState == ConnectionState.done &&
                _getUri(run.verse) != null)
              FlashcardMenuAction.bible,
            FlashcardMenuAction.help,
          ];

          // Group the menu items by category for better organization
          final List<PopupMenuEntry<FlashcardMenuAction>> menuItems = [];

          // Add each menu item with dividers between logical groups
          for (int i = 0; i < availableActions.length; i++) {
            final action = availableActions[i];

            // Add dividers between logical groups
            if (i > 0) {
              // Add divider after edit/tags group
              if (action == FlashcardMenuAction.share &&
                  availableActions[i - 1] == FlashcardMenuAction.tags) {
                menuItems.add(const PopupMenuDivider());
              }
              // Add divider before help
              if (action == FlashcardMenuAction.help) {
                menuItems.add(const PopupMenuDivider());
              }
            }

            // Create menu item with icon and text
            menuItems.add(
              PopupMenuItem<FlashcardMenuAction>(
                value: action,
                child: Row(
                  children: [
                    Icon(
                      action.icon,
                      size: 22,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _getMenuItemText(ctx, action),
                        style: const TextStyle(fontSize: 16),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return PopupMenuButton<FlashcardMenuAction>(
            icon: const Icon(Icons.more_vert_rounded),
            onSelected: (FlashcardMenuAction action) => _do(ctx, run, action),
            tooltip: L10n.of(ctx).t8('Button.menu'),
            itemBuilder: (BuildContext context) => menuItems,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          );
        });
  }

  // Helper method to get localized text for menu items
  String _getMenuItemText(BuildContext ctx, FlashcardMenuAction action) {
    switch (action) {
      case FlashcardMenuAction.edit:
        return L10n.of(ctx).t8('Button.edit');
      case FlashcardMenuAction.study:
        return L10n.of(ctx).t8('Study.title');
      case FlashcardMenuAction.share:
        return L10n.of(ctx).t8('Verse.share.title');
      case FlashcardMenuAction.shareStop:
        return L10n.of(ctx).t8('Verse.shareStop.title');
      case FlashcardMenuAction.tags:
        return L10n.of(ctx).t8('Tags.title');
      case FlashcardMenuAction.bible:
        return L10n.of(ctx).t8('Verse.bible');
      case FlashcardMenuAction.help:
        return L10n.of(ctx).t8('Documentation.title');
    }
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
      case FlashcardMenuAction.shareStop:
        return onShareStop!(run.verse);
      case FlashcardMenuAction.tags:
        return _tags(ctx, run.verse);
      case FlashcardMenuAction.bible:
        return _bible(ctx, run.verse);
      case FlashcardMenuAction.help:
        return _help(ctx);
    }
  }

  Future _tags(BuildContext ctx, Verse verse) async {
    final flashcardBloc = BlocProvider.of<FlashcardBloc>(ctx);
    final updatedVerses = await showDialog<List<Verse>>(
        context: ctx,
        builder: (BuildContext context) {
          return TagSelectionDialog(
            tags: List.from((BlocProvider.of<TagsBloc>(ctx).state
                    as EntitiesLoadSuccess<TagEntity>)
                .items),
            selection: {verse.id: verse},
          );
        });
    if (updatedVerses != null) {
      flashcardBloc.add(FlashcardVerseUpdated(updatedVerses.first));
      I<VersesBloc>().add(EntitiesUpdated(updatedVerses, persist: false));
      I<UndoBloc>().add(UndoAdded([
        Undo(EntityAction.update, [verse])
      ]));
    }
  }

  Future<Uri?> _getUri(Verse verse) async {
    final source = verse.source;
    final books = I<CurrentAccount>().books;
    if (source == null || books.isEmpty) return null; // RETURN
    final query = await I<BibleService>().query(source, verse.reference, books);
    return query?.display;
  }

  void _bible(BuildContext ctx, Verse verse) async {
    final source = verse.source;
    final books = I<CurrentAccount>().books;
    if (source == null || books.isEmpty) return; // RETURN
    var uri = await _getUri(verse);
    if (uri != null) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  void _help(BuildContext ctx) {
    launchDocumentation(ctx, path: 'study/')();
  }
}
