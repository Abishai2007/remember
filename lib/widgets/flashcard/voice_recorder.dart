import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/status.dart';

import '../../theme.dart';

class VoiceRecorder extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return VoiceRecorderState();
  }
}

class VoiceRecorderState extends State<VoiceRecorder> {
  late final AudioPlayer _player = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _player.setVolume(0.5);
  }

  @override
  Widget build(BuildContext ctx) {
    return BlocBuilder<VoiceBloc, VoiceState>(
        builder: (BuildContext ctx, VoiceState state) {
      switch (state.record) {
        case Status.ready:
          return IconButton(
              icon: Icon(
                Icons.mic,
                size: 32,
                color: AppTheme.dark.colorScheme.onPrimary.withOpacity(0.64),
              ),
              onPressed: _start);
        case Status.active:
          return IconButton(
              icon: Icon(
                Icons.mic,
                size: 32,
                color: AppTheme.dark.colorScheme.onPrimary,
              ),
              onPressed: _stop);
        default:
          return SizedBox.shrink();
      }
    });
  }

  void _start() async {
    await _player.setAsset('assets/audio/start_chime.mp3');
    _player.playerStateStream
        .firstWhere(
            (state) => state.processingState == ProcessingState.completed)
        .then((_) => BlocProvider.of<VoiceBloc>(context).add(RecordStarted()));
    await _player.play();
  }

  void _stop() async {
    BlocProvider.of<VoiceBloc>(context).add(RecordStopped());
    await _player.setAsset('assets/audio/stop_chime.mp3');
    await _player.play();
  }
}
