import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:app_core/app_core.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/dialogs/dialogs.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/text_service.dart';
import 'package:remem_me/services/verse_service.dart';
import 'package:repository/repository.dart';

import '../../theme.dart';

// This is the type used by the popup menu.
enum SelectionMenuAction {
  selectAll,
  setTags,
  delete,
  commit,
  remembered,
  moveToNew,
  moveToDue,
  postpone,
}

/// Extension to provide menu item information
extension SelectionMenuInfo on SelectionMenuAction {
  IconData get icon {
    switch (this) {
      case SelectionMenuAction.selectAll:
        return Icons.select_all_rounded;
      case SelectionMenuAction.setTags:
        return Icons.label_rounded;
      case SelectionMenuAction.delete:
        return Icons.delete_rounded;
      case SelectionMenuAction.commit:
        return Icons.launch_rounded;
      case SelectionMenuAction.remembered:
        return Icons.done_all_rounded;
      case SelectionMenuAction.moveToNew:
        return Icons.move_to_inbox_rounded;
      case SelectionMenuAction.moveToDue:
        return Icons.indeterminate_check_box_outlined;
      case SelectionMenuAction.postpone:
        return Icons.update_rounded;
    }
  }

  String getTooltip(BuildContext context) {
    switch (this) {
      case SelectionMenuAction.selectAll:
        return L10n.of(context).t8('Button.selectAll');
      case SelectionMenuAction.setTags:
        return L10n.of(context).t8('Tags.addAndRemove');
      case SelectionMenuAction.delete:
        return L10n.of(context).t8('Verses.delete');
      case SelectionMenuAction.commit:
        return L10n.of(context).t8('Verses.commit');
      case SelectionMenuAction.remembered:
        return L10n.of(context).t8('Verses.remembered');
      case SelectionMenuAction.moveToNew:
        return L10n.of(context).t8('Verses.moveToNew');
      case SelectionMenuAction.moveToDue:
        return L10n.of(context).t8('Verses.moveToDue');
      case SelectionMenuAction.postpone:
        return L10n.of(context).t8('Verses.postpone');
    }
  }
}

class SelectionBar extends StatelessWidget {
  late UndoBloc undoBloc;
  late VersesBloc versesBloc;

  SelectionBar({
    super.key,
  }) {
    undoBloc = I<UndoBloc>();
    versesBloc = I<VersesBloc>();
  }

  @override
  Widget build(BuildContext ctx) {
    return AppBar(
      elevation: 0,
      title: Text(L10n.of(ctx).t8('Verses.selected', [
        BlocProvider.of<SelectionBloc>(ctx).state.selection.length.toString()
      ])),
      leading: IconButton(
          tooltip: L10n.of(ctx).t8('Button.cancel'),
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => BlocProvider.of<SelectionBloc>(ctx)
              .add(const SelectionUpdated({}))),
      actions: _menu(ctx, BlocProvider.of<SelectionBloc>(ctx).state.selection),
    );
  }

  /// Creates a menu for actions related to the selected verses
  List<Widget> _menu(BuildContext ctx, Map<int, Verse> selection) {
    return <Widget>[
      _btnSelectAll(ctx, selection),
      _btnSetTags(ctx, selection),
      _buildPopupMenu(ctx, selection, [
        if (I<TabBloc>().state.isBoxed) ...[
          if ([VerseBox.NEW].contains(I<TabBloc>().state.box)) SelectionMenuAction.commit,
          if ([VerseBox.DUE].contains(I<TabBloc>().state.box)) SelectionMenuAction.remembered,
          if ([VerseBox.KNOWN].contains(I<TabBloc>().state.box)) SelectionMenuAction.moveToDue,
          if ([VerseBox.DUE, VerseBox.KNOWN].contains(I<TabBloc>().state.box)) SelectionMenuAction.moveToNew,
        ],
        if (!I<TabBloc>().state.isBoxed || I<TabBloc>().state.box != VerseBox.NEW) SelectionMenuAction.postpone,
        SelectionMenuAction.delete,
      ])
    ];
  }

  IconButton _btnSelectAll(BuildContext ctx, Map<int, Verse> selection) {
    return IconButton(
      tooltip: L10n.of(ctx).t8('Button.selectAll'),
      icon: const Icon(Icons.select_all_rounded),
      onPressed: () => _do(ctx, selection, SelectionMenuAction.selectAll),
    );
  }

  IconButton _btnSetTags(BuildContext ctx, Map<int, Verse> selection) {
    return IconButton(
      tooltip: L10n.of(ctx).t8('Tags.addAndRemove'),
      icon: const Icon(Icons.label_rounded),
      onPressed: () => _do(ctx, selection, SelectionMenuAction.setTags),
    );
  }

  /// Builds a traditional popup menu with Material 3 styling
  Widget _buildPopupMenu(
    BuildContext ctx,
    Map<int, Verse> selection,
    List<SelectionMenuAction> actions
  ) {
    // Build menu items
    final List<PopupMenuEntry<SelectionMenuAction>> menuItems = [];
    final menuTheme = AppTheme.current(ctx);

    // Add each menu item with dividers between logical groups
    for (int i = 0; i < actions.length; i++) {
      final action = actions[i];

      // Add logical dividers between action groups
      if (i > 0) {
        // Add divider before delete action
        if (action == SelectionMenuAction.delete) {
          menuItems.add(const PopupMenuDivider());
        }
        // Add divider after box-specific actions
        if ((action == SelectionMenuAction.postpone &&
            (actions[i-1] == SelectionMenuAction.moveToNew ||
             actions[i-1] == SelectionMenuAction.moveToDue ||
             actions[i-1] == SelectionMenuAction.remembered ||
             actions[i-1] == SelectionMenuAction.commit))) {
          menuItems.add(const PopupMenuDivider());
        }
      }

      // Create menu item with icon and text
      menuItems.add(
        PopupMenuItem<SelectionMenuAction>(
          value: action,
          child: Row(
            children: [
              Icon(
                action.icon,
                size: 22,
                color: menuTheme.colorScheme.outline,
              ),
              const SizedBox(width: 12),
              Text(
                _getMenuItemText(ctx, action),
                style: TextStyle(
                  fontSize: 16,
                  color: menuTheme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Create popup menu matching FlashcardScreen style
    return PopupMenuButton<SelectionMenuAction>(
      icon: const Icon(Icons.more_vert_rounded),
      onSelected: (SelectionMenuAction action) => _do(ctx, selection, action),
      tooltip: L10n.of(ctx).t8('Button.menu'),
      itemBuilder: (BuildContext context) => menuItems,
      color: menuTheme.colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }

  /// Perfoms actions initiated from the menu
  Future<void> _do(BuildContext ctx, Map<int, Verse> selection,
      SelectionMenuAction action) async {
    switch (action) {
      case SelectionMenuAction.selectAll:
        _selectAll(ctx);
        break;
      case SelectionMenuAction.setTags:
        await _setTags(ctx, selection);
        break;
      case SelectionMenuAction.delete:
        _delete(ctx, selection);
        break;
      case SelectionMenuAction.commit:
        _commit(ctx, selection);
        break;
      case SelectionMenuAction.remembered:
        _remembered(ctx, selection);
        break;
      case SelectionMenuAction.moveToDue:
        _moveToDue(ctx, selection);
        break;
      case SelectionMenuAction.moveToNew:
        _moveToNew(ctx, selection);
        break;
      case SelectionMenuAction.postpone:
        _postpone(ctx, selection);
        break;
    }
  }

  void _selectAll(BuildContext ctx) {
    final tabState = I<TabBloc>().state;
    final VerseBox box = !tabState.isBoxed ? VerseBox.ALL : tabState.box;
    late List<Verse> verses;
    switch (box) {
      case VerseBox.NEW:
        verses = (I<OrderedVersesNewBloc>().state as OrderSuccess).verses;
        break;
      case VerseBox.DUE:
        verses = (I<OrderedVersesDueBloc>().state as OrderSuccess).verses;
        break;
      case VerseBox.KNOWN:
        verses =
            (I<OrderedVersesKnownBloc>().state as OrderSuccess).verses;
        break;
      case VerseBox.ALL:
        verses = (I<OrderedVersesAllBloc>().state as OrderSuccess).verses;
        break;
    }
    BlocProvider.of<SelectionBloc>(ctx).add(SelectionUpdated(
        Map.fromEntries(verses.map((verse) => MapEntry(verse.id, verse)))));
  }

  Future _setTags(BuildContext ctx, Map<int, Verse> selection) async {
    final updatedVerses = await showDialog<List<Verse>>(
        context: ctx,
        builder: (BuildContext context) {
          return Theme(
            data: AppTheme.current(context),
            child: TagSelectionDialog(
              tags: List.from((BlocProvider.of<TagsBloc>(ctx).state
                      as EntitiesLoadSuccess<TagEntity>)
                  .items),
              selection: selection,
            ),
          );
        });
    if (updatedVerses != null) {
      versesBloc.add(EntitiesUpdated(updatedVerses, persist: false));
      undoBloc.add(
          UndoAdded([Undo(EntityAction.update, selection.values.toList())]));
    }
  }

  void _delete(BuildContext ctx, Map<int, Verse> selection) {
    versesBloc.add(EntitiesUpdated<Verse>(selection.values
        .map((verse) => verse.copyWith(deleted: true))
        .toList()));
    undoBloc
        .add(UndoAdded([Undo(EntityAction.delete, selection.values.toList())]));
  }

  void _commit(BuildContext ctx, Map<int, Verse> selection) {
    versesBloc.add(EntitiesUpdated<Verse>(selection.values
        .map((verse) => VerseService().committed(verse))
        .toList()));
    undoBloc
        .add(UndoAdded([Undo(EntityAction.update, selection.values.toList())]));
  }

  void _remembered(BuildContext ctx, Map<int, Verse> selection) {
    final verses = selection.values
        .map((verse) => VerseService().remembered(verse))
        .toList();
    versesBloc.add(EntitiesUpdated<Verse>(verses));
    final scores = verses
        .map((verse) => ScoreEntity(
              vkey: verse.id.toString(),
              date: DateService().today,
              change: TextService().countWordsOfText(verse.passage),
              accountId: verse.accountId,
            ))
        .toList();
    BlocProvider.of<ScoresBloc>(ctx).add(EntitiesAdded(scores));
    undoBloc.add(UndoAdded([
      Undo(EntityAction.update, selection.values.toList()),
      Undo(EntityAction.create, scores),
    ]));
  }

  void _moveToDue(BuildContext ctx, Map<int, Verse> selection) {
    versesBloc.add(EntitiesUpdated<Verse>(selection.values
        .map((verse) => VerseService().movedToDue(verse))
        .toList()));
    undoBloc
        .add(UndoAdded([Undo(EntityAction.update, selection.values.toList())]));
  }

  void _moveToNew(BuildContext ctx, Map<int, Verse> selection) {
    versesBloc.add(EntitiesUpdated<Verse>(selection.values
        .map((verse) => VerseService().movedToNew(verse))
        .toList()));
    undoBloc
        .add(UndoAdded([Undo(EntityAction.update, selection.values.toList())]));
    //Navigator.pop(ctx); see https://medium.com/@felangelov/hi-eliseu-codinhoto-zeucxb-glad-you-enjoyed-the-post-4e2ea186e39f
  }

  Future _postpone(BuildContext ctx, Map<int, Verse> selection) async {
    final updatedVerses = await showDialog<List<Verse>>(
        context: ctx,
        builder: (BuildContext context) {
          return Theme(
            data: AppTheme.current(context),
            child: PostponeDialog(
              selection: selection,
            ),
          );
        });
    if (updatedVerses != null) {
      versesBloc.add(EntitiesUpdated(updatedVerses, persist: false));
      undoBloc.add(
          UndoAdded([Undo(EntityAction.update, selection.values.toList())]));
    }
  }

  String _getMenuItemText(BuildContext ctx, SelectionMenuAction action) {
    switch (action) {
      case SelectionMenuAction.selectAll:
        return L10n.of(ctx).t8('Button.selectAll');
      case SelectionMenuAction.setTags:
        return L10n.of(ctx).t8('Tags.addAndRemove');
      case SelectionMenuAction.delete:
        return L10n.of(ctx).t8('Verses.delete');
      case SelectionMenuAction.commit:
        return L10n.of(ctx).t8('Verses.commit');
      case SelectionMenuAction.remembered:
        return L10n.of(ctx).t8('Verses.remembered');
      case SelectionMenuAction.moveToDue:
        return L10n.of(ctx).t8('Verses.moveToDue');
      case SelectionMenuAction.moveToNew:
        return L10n.of(ctx).t8('Verses.moveToNew');
      case SelectionMenuAction.postpone:
        return L10n.of(ctx).t8('Verses.postpone');
      default:
        return '';
    }
  }
}
