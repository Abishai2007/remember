import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/blocs/text_to_speech/tts_handler.dart';
import 'package:remem_me/widgets/settings/speech_setting.dart';

class TtsFabRow extends StatelessWidget {
  Widget build(BuildContext ctx) {
    return StreamBuilder<PlaybackState>(
        stream: TtsHandler().playbackState,
        builder: (ctx, snapshot) {
          var buttons = snapshot.data?.playing ?? false
              ? <Widget>[
                  TtsFabSkipPrevious(),
                  SizedBox(width: 10),
                  TtsFabStop(),
                  SizedBox(width: 10),
                  TtsFabPause(),
                  SizedBox(width: 10),
                  TtsFabSkipNext(),
                  SizedBox(width: 10),
                  SpeechSetting()
                ]
              : <Widget>[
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
        TtsHandler().pause();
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
        TtsHandler().play();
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
        TtsHandler().stop();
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
        TtsHandler().skipToNext();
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
        TtsHandler().skipToPrevious();
      },
      child: Icon(
        Icons.skip_previous_rounded,
        color: Colors.white,
      ),
    );
  }
}
