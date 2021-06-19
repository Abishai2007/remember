import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/study/study.dart';
import 'package:remem_me/theme.dart';
import 'package:remem_me/widgets/study/study.dart';

class TypingControl extends StudyControl<Typing> {
  @override
  Widget build(BuildContext ctx) {
    return BlocBuilder<StudyBloc, StudyState>(
        builder: (BuildContext ctx, StudyState state) {
      return Container(
          height: 32, alignment: Alignment.center, child: bar(ctx, state));
    });
  }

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
            padding: EdgeInsets.only(left: 8, right: 8),
              constraints: BoxConstraints(minWidth: 32),
              decoration: BoxDecoration(
                color: _state.isCorrect == null
                    ? AppTheme.dark.colorScheme.surface
                    : _state.isCorrect
                        ? AppTheme.dark.colorScheme.secondary
                        : AppTheme.dark.colorScheme.primary,
                borderRadius: BorderRadius.all(Radius.circular(8)),
              ),
              child: Center(child: Text(
                _state.letters ?? '',
                style: AppTheme.dark.textTheme.button
                    .copyWith(fontSize: 18, fontWeight: FontWeight.w400),
              )),
              height: 32),
          SizedBox.shrink(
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
