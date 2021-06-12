import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/blocs/study/study.dart';

import 'study.dart';

class LineUpControl extends StudyControl<LineUp> {
  @override
  List<Widget> buttons(BuildContext ctx, LineUp state) {
    return [
      _btnHints(ctx, state),
      Expanded(
          child: state.isComplete
              ? _btnMenu(ctx)
              : Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _btnNextWord(ctx),
                    _btnNextLine(ctx),
                  ],
                )),
      _btnRetract(state, ctx),
    ];
  }

  IconButton _btnHints(BuildContext ctx, LineUp state) {
    return IconButton(
        onPressed: state.isComplete ? null : () => _nextHint(ctx, state),
        icon: Icon(_hintIcon(ctx, state)));
  }

  IconData _hintIcon(BuildContext ctx, LineUp state) {
    final p = state.hasPlaceholders, i = state.hasInitials;
    if (p && i) return Icons.format_underline_rounded;
    if (p && !i) return Icons.minimize_rounded;
    if (!p && i) return Icons.title_outlined;
    if (!p && !i) return Icons.help_outline_rounded;
  }

  Hinted _nextHint(BuildContext ctx, LineUp state) {
    BlocProvider.of<StudyBloc>(ctx).add(Hinted(
        hasPlaceholders: !state.hasPlaceholders,
        hasInitials: state.hasPlaceholders == state.hasInitials));
  }

  IconButton _btnMenu(BuildContext ctx) {
    return IconButton(
        onPressed: () {
          BlocProvider.of<StudyBloc>(ctx).add(StudyStarted());
        },
        icon: Icon(Icons.more_horiz_rounded));
  }

  IconButton _btnNextWord(BuildContext ctx) {
    return IconButton(
        onPressed: () {
          BlocProvider.of<StudyBloc>(ctx).add(Advanced(byLine: false));
        },
        icon: Icon(Icons.plus_one_rounded, size: 32));
  }

  IconButton _btnNextLine(BuildContext ctx) {
    return IconButton(
        onPressed: () {
          BlocProvider.of<StudyBloc>(ctx).add(Advanced(byLine: true));
        },
        icon: Icon(Icons.playlist_add_rounded, size: 32));
  }

  IconButton _btnRetract(LineUp state, BuildContext ctx) {
    return IconButton(
        onPressed: state.revealed.word > -1
            ? () {
                BlocProvider.of<StudyBloc>(ctx).add(Retracted());
              }
            : null,
        icon: Icon(Icons.backspace_outlined));
  }
}
