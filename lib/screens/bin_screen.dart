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
    return Scaffold(
      appBar: AppBar(
        title: Text(L10n.of(ctx).t8('Bin.title')),
      ),
      body: content(ctx),
    );
  }

  Widget content(BuildContext ctx) {
    return BlocBuilder<BinBloc, BinState>(
      builder: (BuildContext ctx, BinState state) {
        if (state is BinLoadSuccess) {
          return Stack(children: [
            _listWidget(ctx, state.entities),
            if (state.isUpdating) LoadingIndicator(),
          ]);
        } else {
          return Text('Loading...');
        }
      },
    );
  }

  Widget _listWidget(BuildContext ctx, List<Entity> entities) {
    return entities.length > 0
        ? ListView.builder(
            itemCount: entities.length,
            itemBuilder: (ctx, itemPosition) {
              Entity tag = entities[itemPosition];
              return _entityItem(ctx, tag);
            },
          )
        : Text('No waste.');
  }

  Widget _entityItem(BuildContext ctx, Entity entity) {
    final l10n = L10n.of(ctx);
    final date = DateFormat.yMMMd(l10n.locale.toString()).add_Hms()
        .format(DateTime.fromMillisecondsSinceEpoch(entity.modified));
    return ListTile(
      leading: Icon(_typeIcon(ctx, entity)),
      title: Text(entity.label, overflow: TextOverflow.ellipsis),
      subtitle: Text(l10n.t8('Bin.deletedOn', [date])),
      selected: false,
      trailing: Checkbox(
        value: false,
        onChanged: (bool value) {},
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
