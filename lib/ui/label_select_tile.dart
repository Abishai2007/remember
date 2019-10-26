import 'package:flutter/material.dart';
import 'package:remem_me/bloc/bloc_provider.dart';
import 'package:remem_me/bloc/overview_bloc.dart';
import 'package:remem_me/repository/label_repository.dart';

/// List item with checkbox to attach/remove a label to selected verses
class LabelSelectTile extends StatelessWidget {
  LabelSelectTile(this.verseIds, this.labelId);
  final List<int> verseIds;
  final int labelId;

  @override
  Widget build(BuildContext ctx) {
    final bloc = BlocProvider.of<OverviewBloc>(ctx);
    return CheckboxListTile(
      title: const Text('Animate Slowly'),
      value: true,
      onChanged: (bool value) async {
//          setState(() {});
        if (value) {
          await LabelRepository.instance.attachLabel(verseIds, labelId);
        } else {
          await LabelRepository.instance.removeLabel(verseIds, labelId);
        }
        bloc.fetchVerses();
        bloc.fetchLabels();
      },
      secondary: const Icon(Icons.label),
    );
  }

}
