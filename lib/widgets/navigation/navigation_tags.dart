import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/entities/entities.dart';
import 'package:remem_me/routes.dart';
import 'package:repository_core/repository_core.dart';

import '../../l10n.dart';

class NavigationTags extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return BlocBuilder<FilteredVersesBloc, FilteredVersesState>(
        builder: (context, state) {
      if (state is FilteredVersesLoadSuccess) {
        final tags = (BlocProvider.of<TagsBloc>(context).state
                as EntitiesLoadSuccess<Tag>)
            .entities;
        return Column(
            children: tags
                .map((Tag tag) => ListTile(
                      leading: Icon(state.activeFilter.tags.contains(tag.id) ? Icons.label_off_outlined : Icons.label_outline),
                      title: Text(tag.text),
                      onTap: () {},
                    ))
                .toList());
      } else {
        return SizedBox.shrink();
      }
    });

    return Column(children: [
      ListTile(
        leading: Icon(Icons.trending_up),
        title: Text(L10ns.of(ctx).t8('scores')),
        onTap: () async {
          Navigator.pop(ctx);
          Navigator.pushNamed(
            ctx,
            RememMeRoutes.scores,
          );
        },
      ),
      ListTile(
        leading: Icon(Icons.label),
        title: Text(L10ns.of(ctx).t8('menu_sets')),
        onTap: () async {
          Navigator.pop(ctx);
          Navigator.pushNamed(
            ctx,
            RememMeRoutes.tags,
          );
        },
      ),
    ]);
  }
}
