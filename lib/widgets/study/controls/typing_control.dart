import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/study/study.dart';
import 'package:remem_me/widgets/study/study.dart';

class TypingControl extends StudyControl<Typing> {
  final TextEditingController typingController;

  TypingControl(this.typingController,
      {required AnimationCallback onIn,
      required AnimationCallback onOut})
      : super(onIn: onIn, onOut: onOut);

  @override
  Widget build(BuildContext ctx) {
    return BlocConsumer<StudyBloc, StudyState>(
        listener: (BuildContext ctx, StudyState state) => onIn((_) {}),
        builder: (BuildContext ctx, StudyState state) {
          return Container(
              height: 32,
              alignment: Alignment.center,
              child: bar(ctx, state as Typing));
        });
  }

  @override
  Widget bar(BuildContext ctx, Typing state) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      mainAxisSize: MainAxisSize.max,
      children: buttons(ctx, state),
    );
  }

  @override
  List<Widget> buttons(BuildContext ctx, Typing state) {
    final p = state.placeholders != null, i = state.initials != null;
    return [
      HintButton(
        small: true,
        ifPlaceholders: (state) => !i,
        ifInitials: (state) => !i && p,
      ),
      state.isComplete ? MenuButton(onOut: onOut) : TypingBox(typingController,),
      RetractButton(small: true),
    ];
  }
}
