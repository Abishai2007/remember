import 'package:flutter/material.dart';
import 'package:remem_me/bloc/overview_bloc.dart';
import 'package:remem_me/database/database.dart';
import 'package:rxdart/rxdart.dart';
import 'package:tuple/tuple.dart';

/// Dialog for editing the name of a tag
class TagSelectDialog extends StatelessWidget {
  TagSelectDialog(this.bloc);

  final OverviewBloc bloc;

  @override
  Widget build(BuildContext ctx) {
    bloc.fetchSelectedTags();
    final combined$ = Observable.combineLatest2(bloc.tags$, bloc.selectedTags$,
            (List<Tag> tags, List<int> selectedTags) =>
                Tuple2(tags, selectedTags));

    return StreamBuilder(
      stream: combined$,
      builder: (BuildContext context, AsyncSnapshot<Tuple2<List<Tag>, List<int>>> snapshot) =>
          SimpleDialog(
              children: snapshot.hasData
                  ? _optionList(ctx, snapshot.data.item1, snapshot.data.item2)
                  : []), // todo: option to add a new tag
    );
  }

  List<Widget> _optionList(BuildContext ctx, List<Tag> tags, List<int> selectedTags) {
    return tags
        .map((tag) => _option(
            ctx, tag, selectedTags.contains(tag.id)))
        .toList();
  }

  Widget _option(BuildContext ctx, Tag tag, bool isSelected) {
    return CheckboxListTile(
      title: Text(tag.name),
      value: isSelected,
      onChanged: (bool value) async {
        if (value) {
          await bloc.attachTagToSelectedVerses(tag);
        } else {
          await bloc.removeTagFromSelectedVerses(tag);
        }
        bloc.fetchSelectedTags();
        bloc.fetchTags();
        bloc.fetchVerses();
      },
      secondary: const Icon(Icons.label),
    );
  }
}
