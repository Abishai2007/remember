import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/blocs/bin/bin.dart';
import 'package:remem_me/widgets/loading_indicator.dart';
import 'package:repository_core/repository_core.dart';

/// Navigation endpoint for tag management
/// Creates a TagScreen
/// Screen for viewing and managing a list of tags
class BinScreen extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return BlocBuilder<BinBloc, BinState>(
        builder: (BuildContext ctx, BinState state) {
      final hasSelection =
          state is BinLoadSuccess && state.selection.isNotEmpty;
      final l10n = L10n.of(ctx);
      final bloc = BlocProvider.of<BinBloc>(ctx);
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n.t8('Bin.title')),
          actions: [
            if (hasSelection)
              ElevatedButton(
                child: Text(l10n.t8('Bin.restore')),
                onPressed: () => bloc.add(Restored()),
              ),
            if (hasSelection)
              ElevatedButton(
                child: Text(l10n.t8('Bin.clear')),  // todo: clear bin
                onPressed: () => bloc.add(Shredded()),
              ),
            // if (hasSelection) IconButton(onPressed: () {}, icon: Icon(Icons.restore_from_trash_rounded)),
            // if (!hasSelection) IconButton(onPressed: () {}, icon: Icon(Icons.delete_forever_rounded)),
          ],
        ),
        body: content(ctx, state),
      );
    });
  }

  Widget content(BuildContext ctx, BinState state) {
    if (state is BinLoadSuccess) {
      return Stack(children: [
        _listWidget(ctx, state),
        if (state.isUpdating) LoadingIndicator(),
      ]);
    } else {
      return Text('Loading...');
    }
  }

  Widget _listWidget(BuildContext ctx, BinLoadSuccess state) {
    return state.entities.length > 0
        ? ListView.builder(
            itemCount: state.entities.length,
            itemBuilder: (ctx, itemPosition) {
              Entity tag = state.entities[itemPosition];
              return _entityItem(ctx, tag, state);
            },
          )
        : Text('No waste.');
  }

  Widget _entityItem(BuildContext ctx, Entity entity, BinLoadSuccess state) {
    final l10n = L10n.of(ctx);
    final date = DateFormat.yMMMd(l10n.locale.toString())
        .add_Hms()
        .format(DateTime.fromMillisecondsSinceEpoch(entity.modified));
    final isSelected = state.selection.keys.contains(entity.id);
    return ListTile(
      leading: Icon(_typeIcon(ctx, entity)),
      title: Text(entity.label, overflow: TextOverflow.ellipsis),
      subtitle: Text(l10n.t8('Bin.deletedOn', [date])),
      selected: isSelected,
      trailing: Checkbox(
        value: isSelected,
        onChanged: (bool value) =>
            BlocProvider.of<BinBloc>(ctx).add(WasteSelected(entity)),
      ),
    );
  }

  IconData _typeIcon(BuildContext ctx, Entity entity) {
    switch (entity.runtimeType) {
      case AccountEntity:
        return Icons.folder_shared_rounded;
      case VerseEntity:
        return Icons.menu_book_rounded;
      case TagEntity:
        return Icons.label_rounded;
    }
  }
}
