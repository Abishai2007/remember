import 'package:flutter/material.dart';
import 'package:remem_me/bloc/overview_bloc.dart';
import 'package:remem_me/model/label.dart';
import 'package:rxdart/rxdart.dart';
import 'package:tuple/tuple.dart';

/// Dialog for editing the name of a label
class LabelSelectDialog extends StatelessWidget {
  LabelSelectDialog(this.bloc);

  final OverviewBloc bloc;

  @override
  Widget build(BuildContext ctx) {
    bloc.fetchSelectedLabels();
    final combined$ = Observable.combineLatest2(bloc.labels$, bloc.selectedLabels$,
            (List<Label> labels, List<int> selectedLabels) =>
                Tuple2(labels, selectedLabels));

    return StreamBuilder(
      stream: combined$,
      builder: (BuildContext context, AsyncSnapshot<Tuple2<List<Label>, List<int>>> snapshot) =>
          SimpleDialog(
              children: snapshot.hasData
                  ? _optionList(ctx, snapshot.data.item1, snapshot.data.item2)
                  : []), // todo: option to add a new label
    );
  }

  List<Widget> _optionList(BuildContext ctx, List<Label> labels, List<int> selectedLabels) {
    return labels
        .map((label) => _option(
            ctx, label, selectedLabels.contains(label.id)))
        .toList();
  }

  Widget _option(BuildContext ctx, Label label, bool isSelected) {
    return CheckboxListTile(
      title: Text(label.name),
      value: isSelected,
      onChanged: (bool value) async {
        if (value) {
          await bloc.attachLabelToSelectedVerses(label);
        } else {
          await bloc.removeLabelFromSelectedVerses(label);
        }
        bloc.fetchSelectedLabels();
        bloc.fetchLabels();
        bloc.fetchVerses();
      },
      secondary: const Icon(Icons.label),
    );
  }
}
