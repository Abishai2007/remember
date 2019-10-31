import 'package:flutter/material.dart';
import 'package:remem_me/bloc/overview_bloc.dart';
import 'package:remem_me/model/label.dart';
import 'package:remem_me/repository/label_repository.dart';
import 'package:rxdart/rxdart.dart';
import 'package:tuple/tuple.dart';

/// Dialog for editing the name of a label
class LabelSelectDialog extends StatelessWidget {
  LabelSelectDialog(this.bloc);

  final OverviewBloc bloc;

  @override
  Widget build(BuildContext ctx) {
    bloc.fetchSelectedLabels();
    final combined$ = Observable.combineLatest3(bloc.labels$,
            bloc.selection$, bloc.selectedLabels$,
            (List<Label> labels, List<int> selectedVerses, List<int> selectedLabels) =>
                Tuple3(labels, selectedVerses, selectedLabels));

    return StreamBuilder(
      stream: combined$,
      builder: (BuildContext context, AsyncSnapshot<Tuple3<List<Label>, List<int>, List<int>>> snapshot) =>
          SimpleDialog(
              children: snapshot.hasData
                  ? _optionList(ctx, snapshot.data.item3, snapshot.data.item1,
                      snapshot.data.item2)
                  : []),
    );
  }

  List<Widget> _optionList(BuildContext ctx, List<int> selectedLabels,
      List<Label> labels, List<int> selectedVerses) {
    return labels
        .map((label) => _option(
            ctx, label, selectedLabels.contains(label.id), selectedVerses))
        .toList();
  }

  Widget _option(BuildContext ctx, Label label, bool isSelected,
      List<int> selectedVerses) {
    return CheckboxListTile(
      title: Text(label.name),
      value: isSelected,
      onChanged: (bool value) async {
        if (value) {
          await LabelRepository.instance.attachLabel(selectedVerses, label.id);
        } else {
          await LabelRepository.instance.removeLabel(selectedVerses, label.id);
        }
        bloc.fetchSelectedLabels();
        bloc.fetchLabels();
      },
      secondary: const Icon(Icons.label),
    );
  }
}
