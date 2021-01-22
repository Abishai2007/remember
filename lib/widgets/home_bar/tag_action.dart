import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/entities/entities.dart';
import 'package:remem_me/dialogs/dialogs.dart';
import 'package:repository_core/repository_core.dart';

class TagAction extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TagsBloc, EntitiesState<TagEntity>>(
        builder: (ctx, EntitiesState<TagEntity> state) {
      return IconButton(
        onPressed: () async {
          final tagSelection = await showDialog<Map<TagEntity, bool>>(
              context: ctx,
              builder: (BuildContext context) {
                return TagSelectionDialog(
                    tags: (BlocProvider.of<TagsBloc>(ctx).state
                            as EntitiesLoadSuccess<TagEntity>)
                        .entities,
                    selection: BlocProvider.of<SelectionBloc>(ctx).state,
                );
              });
          if(tagSelection != null) {
            BlocProvider.of<SelectionBloc>(ctx).add(TagsChanged(tagSelection));
          }
        },
        icon: Icon(Icons.label),
      );
    });
  }
}
