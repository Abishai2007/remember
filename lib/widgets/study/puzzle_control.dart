import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/study/study.dart';
import 'package:remem_me/widgets/study/study.dart';

import '../../theme.dart';

class PuzzleControl extends StudyControl {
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

  List<Widget> buttons(BuildContext ctx, StudyState state) {
    return List<Widget>.generate(3, (index) => Padding(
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
              splashColor: Colors.white.withOpacity(0.1),
              onTap: () {},
              child: Container(
                  height: double.infinity,
                  padding: EdgeInsets.all(8),
                  alignment: Alignment.center,
                  child: Text('word4', style: Theme.of(ctx).textTheme.subtitle1))),
        ))));
  }
}
