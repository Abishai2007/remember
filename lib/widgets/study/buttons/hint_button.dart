import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/study/study.dart';

class HintButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StudyBloc, StudyState>(
        builder: (BuildContext ctx, StudyState state) {
          return IconButton(
              onPressed: state.isComplete ? null : () => nextHint(ctx, state),
              icon: Icon(hintIcon(ctx, state)));
        });
  }

  IconData hintIcon(BuildContext ctx, LineUp state) {
    final p = state.hasPlaceholders, i = state.hasInitials;
    if (p && i) return Icons.format_underline_rounded;
    if (p && !i) return Icons.minimize_rounded;
    if (!p && i) return Icons.title_outlined;
    return Icons.help_outline_rounded; // !p && !i
  }

  void nextHint(BuildContext ctx, LineUp state) {
    BlocProvider.of<StudyBloc>(ctx).add(Hinted(
        hasPlaceholders: !state.hasPlaceholders,
        hasInitials: state.hasPlaceholders == state.hasInitials));
  }
}