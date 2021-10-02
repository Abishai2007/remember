import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/blocs/study/study.dart';

import '../study.dart';

class ObfuscationControl extends StudyControl<Obfuscation> {
  ObfuscationControl(
      {required AnimationCallback onIn, required AnimationCallback onOut})
      : super(onIn: onIn, onOut: onOut);

  @override
  List<Widget> buttons(BuildContext ctx, Obfuscation state) {
    if (state.isComplete) {
      return [
        IconButton(
            tooltip: L10n.of(ctx)!.t8('Button.menu'),
            onPressed: () => onOut(
                (_) => BlocProvider.of<StudyBloc>(ctx).add(StudyStarted())),
            icon: Icon(Icons.more_horiz_rounded)),
      ];
    } else {
      return [
        IconButton(
            tooltip: L10n.of(ctx)!.t8('Study.obfuscate'),
            onPressed: () {
              BlocProvider.of<StudyBloc>(ctx).add(Obfuscated());
            },
            icon: Icon(Icons.wb_cloudy_rounded)),
      ];
    }
  }
}
