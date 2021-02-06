import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/entities/entities.dart';
import 'package:remem_me/models/models.dart';

class NavigationTags extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return BlocBuilder<TaggedVersesBloc, TaggedVersesState>(
        builder: (context, state) {
      if (state is TaggedVersesLoadSuccess) {
        return Column(
            children: state.tags
                .map((tag) => ListTile(
                      leading: Icon(tag.included != null
                          ? tag.included
                              ? Icons.label_rounded
                              : Icons.label_off_outlined
                          : Icons.label_outline_rounded),
                      title: Text(tag.text),
                      trailing: Text(tag.size.toString()),
                      onTap: () {
                        (BlocProvider.of<TagsBloc>(context))
                            .add(EntityUpdated<Tag>(_nextState(tag)));
                      },
                    ))
                .toList());
      } else {
        return SizedBox.shrink();
      }
    });
  }

  Tag _nextState(Tag tag) {
    if (tag.included == false) {
      return tag.copyWith(nullValues: ['included']);
    } else if (tag.included == true) {
      return tag.copyWith(included: false);
    } else {
      return tag.copyWith(included: true);
    }
  }
}
