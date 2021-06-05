import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/study/study.dart';
import 'package:remem_me/utils/color.dart';
import 'package:remem_me/widgets/study/study.dart';

import '../../theme.dart';

class PuzzleControl extends StudyControl<Puzzle> {
  @override
  Widget build(BuildContext ctx) {
    return BlocBuilder<StudyBloc, StudyState>(
        builder: (BuildContext ctx, StudyState state) {
      return Theme(
          data: AppTheme.dark,
          child: Container(
              height: 56,
              alignment: Alignment.center,
              child: new ListView(
                shrinkWrap: true,
                scrollDirection: Axis.horizontal,
                children: buttons(ctx, state),
              )));
    });
  }

  List<Widget> buttons(BuildContext ctx, Puzzle state) {
    final indices =
        Iterable<int>.generate(state.choice.options.length).toList();

    return indices
        .map((i) => Padding(
            padding: EdgeInsets.symmetric(vertical: 1, horizontal: 0.5),
            child: Container(
                clipBehavior: Clip.hardEdge,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Theme.of(ctx).colorScheme.surface,
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                      highlightColor: i == state.choice.solution
                          ? FlatDark.amber.withOpacity(0.5)
                          : FlatDark.indigo.withOpacity(0.5),
                      splashColor: i == state.choice.solution
                          ? Flat.amber.withOpacity(0.5)
                          : Flat.indigo.withOpacity(0.5),
                      onTap: () => BlocProvider.of<StudyBloc>(ctx)
                          .add(Puzzled(i == state.choice.solution)),
                      child: Container(
                          height: double.infinity,
                          padding: EdgeInsets.all(8),
                          alignment: Alignment.center,
                          child: Text(state.choice.options[i],
                              style: Theme.of(ctx).textTheme.subtitle1))),
                ))))
        .toList();
  }
}
