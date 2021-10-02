import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/blocs/study/study.dart';

import '../study.dart';

class StudyControl<T extends Study> extends StatelessWidget {
  final AnimationCallback onIn;
  final AnimationCallback onOut;

  const StudyControl({Key? key, required this.onOut, required this.onIn})
      : super(key: key);

  @override
  Widget build(BuildContext ctx) {
    return BlocConsumer<StudyBloc, StudyState>(
        listener: (BuildContext ctx, StudyState state) => onIn((_) {}),
        builder: (BuildContext ctx, StudyState state) {
          return Container(
              height: 56,
              alignment: Alignment.center,
              child: state is Study ? bar(ctx, state as T) : SizedBox.shrink());
        });
  }

  Widget bar(BuildContext ctx, T state) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      mainAxisSize: MainAxisSize.max,
      children: buttons(ctx, state),
    );
  }

  List<Widget> buttons(BuildContext ctx, T state) {
    return [
      IconButton(
          tooltip: L10n.of(ctx)!.t8('Study.obfuscate'),
          onPressed: () =>
              onOut((_) => BlocProvider.of<StudyBloc>(ctx).add(Obfuscated())),
          icon: Icon(Icons.wb_cloudy_rounded)),
      IconButton(
          tooltip: L10n.of(ctx)!.t8('Study.puzzle'),
          onPressed: () =>
              onOut((_) => BlocProvider.of<StudyBloc>(ctx).add(Puzzled())),
          icon: Icon(Icons.extension_rounded)),
      IconButton(
          tooltip: L10n.of(ctx)!.t8('Study.lineUp'),
          onPressed: () =>
              onOut((_) => BlocProvider.of<StudyBloc>(ctx).add(LinedUp())),
          icon: Icon(Icons.subject_rounded)),
      IconButton(
          tooltip: L10n.of(ctx)!.t8('Study.typing'),
          onPressed: () =>
              onOut((_) => BlocProvider.of<StudyBloc>(ctx).add(Typed())),
          icon: Icon(Icons.keyboard_rounded)),
    ];
  }
}
