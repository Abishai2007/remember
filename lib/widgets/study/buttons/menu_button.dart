import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/blocs/study/study.dart';
import 'package:remem_me/widgets/study/study.dart';

class MenuButton extends StudyButton {
  final AnimationCallback onOut;

  const MenuButton({Key? key, required this.onOut, bool small = false})
      : super(key: key, small: small);

  @override
  Widget build(BuildContext ctx) {
    return IconButton(
        tooltip: L10n.of(ctx)!.t8('Button.menu'),
        padding: EdgeInsets.all(small! ? 4.0 : 8.0),
        onPressed: () =>
            onOut((_) => BlocProvider.of<StudyBloc>(ctx).add(StudyStarted())),
        icon: Icon(Icons.more_horiz_rounded));
  }
}
