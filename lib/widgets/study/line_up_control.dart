import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/blocs/study/study.dart';

import 'study.dart';

class LineUpControl extends StudyControl<LineUp> {

  @override
  List<Widget> buttons(BuildContext ctx, LineUp state) {
    if (state.isComplete) {
      return [
        IconButton(
            onPressed: () {
              BlocProvider.of<StudyBloc>(ctx).add(StudyStarted());
            },
            icon: Icon(Icons.more_horiz_rounded)),
      ];
    } else {
      return [
        TextButton(
            onPressed: () {
              BlocProvider.of<StudyBloc>(ctx).add(Advanced(byLine: false));
            },
            child: Text(L10n.of(ctx).t8('next_word'))),
        TextButton(
            onPressed: () {
              BlocProvider.of<StudyBloc>(ctx).add(Advanced(byLine: true));
            },
            child: Text(L10n.of(ctx).t8('next_line'))),
        IconButton(
            onPressed: () {
              BlocProvider.of<StudyBloc>(ctx).add(Retracted());
            },
            icon: Icon(Icons.backspace_rounded)),
      ];
    }
  }
}
