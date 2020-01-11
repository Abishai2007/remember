import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:remem_me/bloc/overview_bloc.dart';
import 'package:remem_me/repository/tag_repository.dart';

/// List item with checkbox to attach/remove a tag to selected verses
class TagSelectTile extends StatelessWidget {
  TagSelectTile(this.verseIds, this.tagId);
  final List<String> verseIds;
  final String tagId;

  @override
  Widget build(BuildContext ctx) {
    final bloc = Provider.of<OverviewBloc>(ctx);
    return CheckboxListTile(
      title: const Text('Animate Slowly'),
      value: true,
      onChanged: (bool value) async {
//          setState(() {});
        if (value) {
          await TagRepository.instance.attachTags(verseIds, [tagId]);
        } else {
          await TagRepository.instance.removeTag(verseIds, tagId);
        }
        bloc.fetchVerses();
        bloc.fetchTags();
      },
      secondary: const Icon(Icons.label),
    );
  }

}
