import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/study/study.dart';

class MenuButton extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return IconButton(
        onPressed: () {
          BlocProvider.of<StudyBloc>(ctx).add(StudyStarted());
        },
        icon: Icon(Icons.more_horiz_rounded));
  }

}