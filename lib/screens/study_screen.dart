import 'package:app_core/app_core.dart';
import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/current_account/current_account.dart';
import 'package:remem_me/blocs/study/study.dart';
import 'package:remem_me/blocs/text_to_speech/tts_handler.dart';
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
                    icon: const Icon(Icons.arrow_back_rounded),
                    onPressed: () => BlocProvider.of<StudyBloc>(ctx)
                        .add(const StudyStarted()),
                  )
                : null,
            title: Text(_title(ctx, state)),
            elevation: 4.0,
            actions: [StudySetting()]),
        body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(child: TextPane(state)),
          Theme(
              data: AppTheme.dark,
              child: BottomAppBar(
                elevation: 4.0,
                child: StudyAnimator(),
              ))
        ]),
        resizeToAvoidBottomInset: true,
      );
    });
  }

  String _title(BuildContext ctx, StudyState state) {
    final CurrentAccount currentAccount = di.get<CurrentAccount>();
    if(state is Study) {
      if(currentAccount.topicPreferred && state.verse.topic != null &&
          state.verse.topic!.isNotEmpty) {
        return state.verse.topic!;
      }
      if(!currentAccount.referenceIncluded) {
        return state.verse.reference;
      }
    }
    return L10n.of(ctx).t8('Study.title');
  }
}
