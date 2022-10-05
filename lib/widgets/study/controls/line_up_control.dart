import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:app_core/app_core.dart';
import 'package:remem_me/blocs/study/study.dart';

import '../../../blocs/blocs.dart';
import '../study.dart';

class LineUpControl extends StudyControl<LineUp> {
  LineUpControl(
      {required AnimationCallback onIn, required AnimationCallback onOut})
      : super(onIn: onIn, onOut: onOut);

  @override
  List<Widget> buttons(BuildContext ctx, LineUp state) {
    final p = state.placeholders != null, i = state.initials != null;
    return [
      HintButton(
        ifPlaceholders: (state) => state.placeholders == null,
        ifInitials: (state) => p == i &&
            di.get<CurrentAccount>().language.languageCode != 'zh',
      ),
      Expanded(
          child: state.isComplete
              ? MenuButton(onOut: onOut)
              : Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _btnNextWord(ctx),
                    _btnNextLine(ctx),
                  ],
                )),
      RetractButton(),
    ];
  }

  IconButton _btnNextWord(BuildContext ctx) {
    return IconButton(
        tooltip: L10n.of(ctx).t8('Study.nextWord'),
        onPressed: () {
          BlocProvider.of<StudyBloc>(ctx).add(LinedUp(byLine: false));
        },
        icon: Icon(Icons.plus_one_rounded));
  }

  IconButton _btnNextLine(BuildContext ctx) {
    return IconButton(
        tooltip: L10n.of(ctx).t8('Study.nextLine'),
        onPressed: () {
          BlocProvider.of<StudyBloc>(ctx).add(LinedUp(byLine: true));
        },
        icon: Icon(Icons.playlist_add_rounded));
  }
}
