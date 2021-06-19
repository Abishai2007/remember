import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/study/study.dart';
import 'package:remem_me/theme.dart';
import 'package:remem_me/widgets/study/study.dart';

class TypingControl extends StudyControl<Typing> {
  @override
  List<Widget> buttons(BuildContext ctx, Typing state) {
    return [
      TypingBox(),
    ];
  }
}


class TypingBox extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return BlocBuilder<StudyBloc, StudyState>(
        builder: (BuildContext ctx, StudyState state) {
      final _state = state as Typing;
      final textController = TextEditingController();
      return Row(
        children: [
          Container(
              color: _state.isCorrect == null
                  ? Colors.purple
                  : _state.isCorrect
                      ? Colors.amber
                      : Colors.indigo,
              child: Text(_state.letters ?? ''),
              width: 56),
          SizedBox(
              width: 50,
              child: TextField(
                controller: textController,
                autofocus: true,
                showCursor: false,
                onChanged: (value) {
                  textController.clear();
                  BlocProvider.of<StudyBloc>(ctx).add(Typed(letters: value));
                },
              ))
        ],
      );
    });
  }
}
