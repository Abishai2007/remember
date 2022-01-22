import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/study/study.dart';
import 'package:remem_me/blocs/text_to_speech/tts.dart';
import 'package:remem_me/services/account_service.dart';
import 'package:remem_me/widgets/settings/study_setting.dart';
import 'package:remem_me/widgets/study/study.dart';

import '../theme.dart';

class StudyScreen extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return BlocBuilder<StudyBloc, StudyState>(
        builder: (BuildContext ctx, StudyState state) {
      return Scaffold(
        appBar: AppBar(
            leading: ([Obfuscation, Puzzle, LineUp, Typing]
                    .contains(state.runtimeType))
                ? IconButton(
                    tooltip: L10n.of(ctx).t8('Button.back'),
                    icon: Icon(Icons.arrow_back_rounded),
                    onPressed: () =>
                        BlocProvider.of<StudyBloc>(ctx).add(StudyStarted()),
                  )
                : null,
            title: Text(
                state is Study && !AccountService().current.referenceIncluded
                    ? state.verse!.reference
                    : L10n.of(ctx).t8('Study.title')),
            elevation: 4.0,
            actions: [
              if ([Obfuscation, Puzzle, LineUp, Typing]
                  .contains(state.runtimeType))
                StudySetting()
              else if (state is Study)
                _speechButton(ctx, state),
            ]),
        body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(child: TextPane(state)),
          Theme(
              data: AppTheme.dark,
              child: BottomAppBar(
                child: StudyAnimator(),
                //color: Colors.blueGrey[800],
                elevation: 4.0,
              ))
        ]),
        resizeToAvoidBottomInset: true,
      );
    });
  }

  Widget _speechButton(BuildContext ctx, Study study) {
    return BlocBuilder<TtsBloc, TtsState>(
        builder: (BuildContext ctx, TtsState tts) {
      return tts is TtsOn && tts.status == Progress.RUN
          ? IconButton(
              icon: Icon(Icons.stop_rounded),
              onPressed: () {
                BlocProvider.of<TtsBloc>(ctx).add(TtsStopped());
              })
          : IconButton(
              icon: Icon(Icons.play_arrow_rounded),
              onPressed: () {
                BlocProvider.of<TtsBloc>(ctx).add(TtsStarted(
                    verses: [study.verse!], index: 0, repeat: false));
              });
    });
  }
}
