import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/blocs/text_to_speech/tts.dart';
import 'package:remem_me/widgets/settings/speech_setting.dart';

class TtsFabRow extends StatelessWidget {
  Widget build(BuildContext ctx) {
    return BlocBuilder<TtsBloc, TtsState>(
        builder: (BuildContext ctx, TtsState state) {
      final ttsOn = state as TtsOn;
      var buttons = <Widget>[];
      switch (ttsOn.status) {
        case Progress.RUN:
          buttons = <Widget>[
            TtsFabSkipPrevious(),
            SizedBox(width: 10),
            TtsFabStop(),
            SizedBox(width: 10),
            TtsFabPause(),
            SizedBox(width: 10),
            TtsFabSkipNext(),
            SizedBox(width: 10),
            SpeechSetting()
          ];
          break;
        case Progress.PAUSE:
          buttons = <Widget>[
            TtsFabSkipPrevious(),
            SizedBox(width: 10),
            TtsFabStop(),
            SizedBox(width: 10),
            TtsFabResume(),
            SizedBox(width: 10),
            TtsFabSkipNext(),
            SizedBox(width: 10),
            SpeechSetting()
          ];
          break;
        case Progress.STOP:
          break;
      }
      return Row(mainAxisSize: MainAxisSize.min, children: buttons);
    });
  }
}

class TtsFabPause extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return FloatingActionButton(
      heroTag: 'pauseBtn',
      onPressed: () {
        BlocProvider.of<TtsBloc>(ctx).add(TtsPaused());
      },
      child: Icon(
        Icons.pause_rounded,
        color: Colors.white,
      ),
    );
  }
}

class TtsFabResume extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return FloatingActionButton(
      heroTag: 'resumeBtn',
      onPressed: () {
        BlocProvider.of<TtsBloc>(ctx).add(TtsResumed());
      },
      child: Icon(
        Icons.play_arrow_rounded,
        color: Colors.white,
      ),
    );
  }
}

class TtsFabStop extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return FloatingActionButton(
      heroTag: 'stopBtn',
      onPressed: () {
        BlocProvider.of<TtsBloc>(ctx).add(TtsStopped());
      },
      child: Icon(
        Icons.stop_rounded,
        color: Colors.white,
      ),
    );
  }
}

class TtsFabSkipNext extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return FloatingActionButton(
      heroTag: 'skipNextBtn',
      onPressed: () {
        BlocProvider.of<TtsBloc>(ctx).add(TtsSkipped(1));
      },
      child: Icon(
        Icons.skip_next_rounded,
        color: Colors.white,
      ),
    );
  }
}

class TtsFabSkipPrevious extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return FloatingActionButton(
      heroTag: 'skipPreviousBtn',
      onPressed: () {
        BlocProvider.of<TtsBloc>(ctx).add(TtsSkipped(-1));
      },
      child: Icon(
        Icons.skip_previous_rounded,
        color: Colors.white,
      ),
    );
  }
}
