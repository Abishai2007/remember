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
      TypingListener(),
    ];
  }
}

class TypingListener extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _TypingListenerState();
  }
}

class _TypingListenerState extends State<TypingListener> {
  @override
  Widget build(BuildContext ctx) {
    return BlocBuilder<StudyBloc, StudyState>(
        builder: (BuildContext ctx, StudyState state) {
      final _state = state as Typing;
      return Row(
        children: [
          Text(_state.nextWord),
          Container(
              color: _state.isCorrect == null
                  ? Colors.purple
                  : _state.isCorrect
                      ? Colors.amber
                      : Colors.indigo,
              child: TextField(
                onChanged: (value) {
                  BlocProvider.of<StudyBloc>(ctx).add(Typed(letters: value));
                },
              ),
              width: 56)
        ],
      );
    });
  }
}
