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
import '../theme.dart';
import '../models/flashcard/flashcard_state_selector.dart';
import '../services/bible_service.dart';
import '../util/util.dart';

// This is the type used by the popup menu.
enum FlashcardMenuAction { edit, study, share, shareStop, tags, note, bible, help }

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
      case FlashcardMenuAction.note:
        return Icons.sticky_note_2_outlined;
      case FlashcardMenuAction.bible:
        return Icons.menu_book_rounded;
      case FlashcardMenuAction.help:
        return Icons.help_outline_rounded;
    }
  }

  String getTooltip(BuildContext context) {
    switch (this) {
      case FlashcardMenuAction.edit:
        return L10n.of(context).t8('Button.edit');
      case FlashcardMenuAction.study:
        return L10n.of(context).t8('Study.title');
      case FlashcardMenuAction.share:
        return L10n.of(context).t8('Verse.share.title');
      case FlashcardMenuAction.shareStop:
        return L10n.of(context).t8('Verse.shareStop.title');
      case FlashcardMenuAction.tags:
        return L10n.of(context).t8('Tags.title');
      case FlashcardMenuAction.note:
        return L10n.of(context).t8('Verse.note');
      case FlashcardMenuAction.bible:
        return L10n.of(context).t8('Verse.bible');
      case FlashcardMenuAction.help:
        return L10n.of(context).t8('Documentation.title');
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
    return BlocConsumer<FlashcardBloc, FlashcardState>(
      listener: (ctx, state) {
        // Handle navigation side effects only
        if (state is FlashcardEnd) {
          Navigator.pop(ctx);
        }
      },
      buildWhen: (prev, curr) {
        // Rebuild Scaffold when drawer visibility changes
        if (prev is! FlashcardRun || curr is! FlashcardRun) return true;
        return prev.verse.runtimeType != curr.verse.runtimeType;
      },
      builder: (ctx, state) {
        // Determine drawer widget (null = no drawer button shown)
        Widget? drawer;
        if (state is FlashcardRun &&
            state.verse is ShareVerse &&
            screenSize(ctx) == ScreenSize.small) {
          drawer = NavDrawer();
        }

        return Scaffold(
          appBar: _FlashcardAppBar(
            getTitleText: _titleText,
            getMenu: _menu,
          ),
          drawer: drawer,
          body: _FlashcardBody(noteEnabled: onEdit != null),
        );
      },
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
    return FutureBuilder<Uri?>(
        future: _getBibleMenuData(run.verse),
        builder: (context, snapshot) {
          // Create list of available menu items based on conditions
          final List<FlashcardMenuAction> availableActions = [
            FlashcardMenuAction.study,
            if (onEdit != null) FlashcardMenuAction.edit,
            if (onEdit != null) FlashcardMenuAction.tags,
            if (onEdit != null) FlashcardMenuAction.note,
            FlashcardMenuAction.share,
            if (onShareStop != null && run.verse.shared != null)
              FlashcardMenuAction.shareStop,
            if (snapshot.connectionState == ConnectionState.done &&
                snapshot.data != null)
              FlashcardMenuAction.bible,
            FlashcardMenuAction.help,
          ];

          // Group the menu items by category for better organization
          final List<PopupMenuEntry<FlashcardMenuAction>> menuItems = [];
          final menuTheme = AppTheme.current(ctx);

          // Add each menu item with dividers between logical groups
          for (int i = 0; i < availableActions.length; i++) {
            final action = availableActions[i];

            // Add dividers between logical groups
            if (i > 0) {
              // Add divider after edit/tags/note group
              if (action == FlashcardMenuAction.share &&
                  (availableActions[i - 1] == FlashcardMenuAction.tags ||
                   availableActions[i - 1] == FlashcardMenuAction.note)) {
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
                      color: menuTheme.colorScheme.outline,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _getMenuItemText(ctx, action),
                        style: TextStyle(
                          fontSize: 16,
                          color: menuTheme.colorScheme.onSurface,
                        ),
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
            color: menuTheme.colorScheme.surfaceContainerLow,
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
      case FlashcardMenuAction.note:
        return L10n.of(ctx).t8('Note.title');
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
      case FlashcardMenuAction.note:
        return _note(ctx, run.verse);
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
          return Theme(
            data: AppTheme.current(context),
            child: TagSelectionDialog(
              tags: List.from((BlocProvider.of<TagsBloc>(ctx).state
                      as EntitiesLoadSuccess<TagEntity>)
                  .items),
              selection: {verse.id: verse},
            ),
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

  Future _note(BuildContext ctx, Verse verse) async {
    final flashcardBloc = BlocProvider.of<FlashcardBloc>(ctx);
    final updatedVerse = await showModalBottomSheet<Verse>(
      context: ctx,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => NoteBottomSheet(
        verse: verse,
        onSaved: (v) => flashcardBloc.add(FlashcardVerseUpdated(v)),
      ),
    );
    if (updatedVerse != null) {
      I<UndoBloc>().add(UndoAdded([Undo(EntityAction.update, [verse])]));
    }
  }

  Future<Uri?> _getBibleMenuData(Verse verse) async {
    await I<BibleService>().init(I<CurrentAccount>().language);
    return _getUri(verse);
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

/// Body data - excludes fields that only affect AppBar or Toolbar.
///
/// EXPLICITLY NOT CHECKING:
/// - reverse, flipping (Toolbar only - FlashcardAnimator handles flip via GlobalKey)
/// - revealLines (PassageScroller subscribes independently for animation)
/// - countRemembered, countForgotten (AppBar only)
/// - previous (AppBar menu only)
///
/// Using verse Equatable comparison (includes reference, passage, source, topic, image, level, tags, etc.)
class _BodyData extends FlashcardStateSelector<_BodyData> {
  _BodyData(super.state);

  @override
  List<Object?> get comparisonFields {
    final run = state as FlashcardRun;
    return [
      run.verse,
      run.index,
      run.visible,
      run.box,
      run.inverse,
      run.quizzing,
      run.discrete,
      run.verses.length,
    ];
  }
}

/// AppBar builder with independent BlocSelector subscription
/// This widget is never recreated, so BlocSelector subscription persists
class _FlashcardAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String Function(BuildContext, FlashcardState) getTitleText;
  final List<Widget>? Function(BuildContext, FlashcardRun) getMenu;

  const _FlashcardAppBar({
    required this.getTitleText,
    required this.getMenu,
  });

  @override
  Widget build(BuildContext context) {
    return BlocSelector<FlashcardBloc, FlashcardState, FlashcardState>(
      selector: (state) => state,
      builder: (ctx, state) {
        if (state is! FlashcardRun) {
          return AppBar(title: const Text(''));
        }

        return StackedBar(
          base: AppBar(
            titleSpacing: state.verse is ShareVerse &&
                    screenSize(ctx) != ScreenSize.small
                ? 16.0
                : 0.0,
            title: Text(getTitleText(ctx, state)),
            actions: getMenu(ctx, state),
          ),
          overlay: ProgressBar(
            countWrong: state.countForgotten,
            countToGo: state.verses.length,
            countRight: state.countRemembered,
          ),
        );
      },
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 4.0);
}

/// Body builder with independent BlocSelector subscription
/// Uses _BodyData to filter out toolbar-only changes (reverse, flipping)
class _FlashcardBody extends StatelessWidget {
  final bool noteEnabled;

  const _FlashcardBody({required this.noteEnabled});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<FlashcardBloc, FlashcardState, _BodyData>(
      selector: (state) => _BodyData(state),
      builder: (ctx, data) {
        if (data.state is! FlashcardRun) {
          return const LoadingIndicator();
        }
        return FlashcardController(
          bloc: BlocProvider.of<FlashcardBloc>(ctx),
          state: data.state as FlashcardRun,
          noteEnabled: noteEnabled,
        );
      },
    );
  }
}
