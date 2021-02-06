import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/text_to_speech/tts.dart';
import 'package:remem_me/models/models.dart';

import '../../theme.dart';

class TtsFabRow extends StatelessWidget {
  Widget build(BuildContext ctx) {
    return BlocBuilder<TtsBloc, TtsState>(
        builder: (BuildContext ctx, TtsState state) {
      final ttsOn = state as TtsOn;
      var buttons = <Widget>[];
      switch (ttsOn.status) {
        case PlaybackStatus.PLAYING:
          buttons = <Widget>[TtsFabStop(), SizedBox(width: 10), TtsFabPause()];
          break;
        case PlaybackStatus.PAUSED:
          buttons = <Widget>[TtsFabStop(), SizedBox(width: 10), TtsFabResume()];
          break;
        case PlaybackStatus.STOPPED:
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
      backgroundColor: RememMeTheme.dark.backgroundColor,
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
      backgroundColor: RememMeTheme.dark.backgroundColor,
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
      backgroundColor: RememMeTheme.dark.backgroundColor,
      child: Icon(
        Icons.stop_rounded,
        color: Colors.white,
      ),
    );
  }
}
