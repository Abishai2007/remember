import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/study/study.dart';
import 'package:remem_me/theme.dart';

class StudyControl extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return BlocBuilder<StudyBloc, StudyState>(
        builder: (BuildContext ctx, StudyState state) {
          return Theme(
              data: AppTheme.dark,
              child: Container(
                  height: 56,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      IconButton(onPressed: () {
                        BlocProvider.of<StudyBloc>(ctx).add(Obfuscated());
                      }, icon: Icon(Icons.wb_cloudy_rounded)),
                      IconButton(
                          onPressed: () {}, icon: Icon(Icons.widgets_rounded)),
                      IconButton(
                          onPressed: () {}, icon: Icon(Icons.subject_rounded)),
                      IconButton(
                          onPressed: () {}, icon: Icon(Icons.keyboard_rounded)),
                    ],
                  )));
        });
  }

  List<Widget> buttons(BuildContext ctx, StudyState state) {
    if(state is Obfuscation) {
      if(state.isComplete) {
        return [
          IconButton(onPressed: () {
            BlocProvider.of<StudyBloc>(ctx).add(StudyStarted());
          }, icon: Icon(Icons.circle_rounded)),
        ];
      } else {
        return [
          IconButton(onPressed: () {
            BlocProvider.of<StudyBloc>(ctx).add(Obfuscated());
          }, icon: Icon(Icons.wb_cloudy_rounded)),
        ];
      }
    }

    }
}
